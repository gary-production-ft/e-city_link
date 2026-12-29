import '../../domain/models/bus_route.dart';
import '../../domain/models/bus_stop.dart';
import '../../domain/models/geo_point.dart';
import '../../domain/models/journey_plan.dart';
import '../../domain/repositories/journey_repository.dart';
import '../nashik_mock_data.dart';

class MockJourneyRepository implements JourneyRepository {
  @override
  Future<List<JourneyPlan>> planJourney({
    required String originName,
    required String destinationName,
    DateTime? departAt,
  }) async {
    final String originQuery = originName.trim().toLowerCase();
    final String destQuery = destinationName.trim().toLowerCase();
    if (originQuery.isEmpty || destQuery.isEmpty) {
      return const <JourneyPlan>[];
    }

    final BusStop? originStop = _matchStop(originQuery);
    final BusStop? destStop = _matchStop(destQuery);
    if (originStop == null || destStop == null) {
      return const <JourneyPlan>[];
    }

    if (originStop.id == destStop.id) {
      return const <JourneyPlan>[];
    }

    final DateTime baseTime = departAt ?? DateTime.now();

    // Find direct routes connecting both stops
    final List<BusRoute> directRoutes = NashikMockData.routes.where((route) {
      return route.stopIds.contains(originStop.id) &&
          route.stopIds.contains(destStop.id);
    }).toList();

    final List<JourneyPlan> plans = <JourneyPlan>[];

    for (int i = 0; i < directRoutes.length && plans.length < 2; i++) {
      final BusRoute route = directRoutes[i];
      final int startIdx = route.stopIds.indexOf(originStop.id);
      final int endIdx = route.stopIds.indexOf(destStop.id);
      final int stopsCount = (endIdx - startIdx).abs().clamp(1, 15);
      final int rideMinutes = stopsCount * 4;
      final int walkMinutes = 4 + i;
      final int totalMinutes = rideMinutes + walkMinutes;
      final DateTime arriveTime = baseTime.add(Duration(minutes: totalMinutes));

      final List<GeoPoint> segmentPolyline = _slicePolyline(
        route,
        startIdx,
        endIdx,
      );

      plans.add(
        JourneyPlan(
          id: 'plan-direct-${route.id}',
          originName: originStop.name,
          destinationName: destStop.name,
          departureTimeLabel: _formatTime(baseTime),
          arrivalTimeLabel: _formatTime(arriveTime),
          totalDurationMinutes: totalMinutes,
          walkingMinutes: walkMinutes,
          transfers: 0,
          totalFareInr: route.fareInr,
          segments: <JourneySegment>[
            JourneySegment(
              mode: JourneySegmentMode.walk,
              instruction: 'Walk to ${originStop.name}',
              durationMinutes: 2,
              polyline: <GeoPoint>[originStop.location],
            ),
            JourneySegment(
              mode: JourneySegmentMode.bus,
              instruction: 'Take Route ${route.number} toward ${route.destination}',
              durationMinutes: rideMinutes,
              routeId: route.id,
              routeNumber: route.number,
              fromStopName: originStop.name,
              toStopName: destStop.name,
              stopsCount: stopsCount,
              isElectric: route.isElectric,
              polyline: segmentPolyline,
            ),
            JourneySegment(
              mode: JourneySegmentMode.walk,
              instruction: 'Walk to ${destStop.name}',
              durationMinutes: walkMinutes - 2,
              polyline: <GeoPoint>[destStop.location],
            ),
          ],
        ),
      );
    }

    // Always include a 1-transfer option via CBS hub if fewer than 3 plans
    if (plans.length < 3) {
      final BusRoute leg1Route = NashikMockData.routes.firstWhere(
        (r) => r.stopIds.contains(originStop.id) && r.stopIds.contains('cbs'),
        orElse: () => NashikMockData.routes.first,
      );
      final BusRoute leg2Route = NashikMockData.routes.firstWhere(
        (r) => r.stopIds.contains('cbs') && r.stopIds.contains(destStop.id),
        orElse: () => NashikMockData.routes[2],
      );

      const int totalMinutes = 34;
      final DateTime arriveTime =
          baseTime.add(const Duration(minutes: totalMinutes));

      plans.add(
        JourneyPlan(
          id: 'plan-transfer-cbs',
          originName: originStop.name,
          destinationName: destStop.name,
          departureTimeLabel: _formatTime(baseTime),
          arrivalTimeLabel: _formatTime(arriveTime),
          totalDurationMinutes: totalMinutes,
          walkingMinutes: 6,
          transfers: 1,
          totalFareInr: leg1Route.fareInr + leg2Route.fareInr - 5,
          segments: <JourneySegment>[
            JourneySegment(
              mode: JourneySegmentMode.walk,
              instruction: 'Walk to ${originStop.name}',
              durationMinutes: 3,
              polyline: <GeoPoint>[originStop.location],
            ),
            JourneySegment(
              mode: JourneySegmentMode.bus,
              instruction: 'Take Route ${leg1Route.number} to CBS',
              durationMinutes: 14,
              routeId: leg1Route.id,
              routeNumber: leg1Route.number,
              fromStopName: originStop.name,
              toStopName: 'CBS (Central Bus Stand)',
              stopsCount: 4,
              isElectric: leg1Route.isElectric,
              polyline: leg1Route.polyline,
            ),
            JourneySegment(
              mode: JourneySegmentMode.bus,
              instruction:
                  'Transfer to Route ${leg2Route.number} to ${destStop.name}',
              durationMinutes: 14,
              routeId: leg2Route.id,
              routeNumber: leg2Route.number,
              fromStopName: 'CBS (Central Bus Stand)',
              toStopName: destStop.name,
              stopsCount: 4,
              isElectric: leg2Route.isElectric,
              polyline: leg2Route.polyline,
            ),
            JourneySegment(
              mode: JourneySegmentMode.walk,
              instruction: 'Walk to destination',
              durationMinutes: 3,
              polyline: <GeoPoint>[destStop.location],
            ),
          ],
        ),
      );
    }

    return plans;
  }

  BusStop? _matchStop(String query) {
    for (final BusStop stop in NashikMockData.stops) {
      if (stop.name.toLowerCase().contains(query) ||
          stop.area.toLowerCase().contains(query) ||
          stop.id.toLowerCase() == query) {
        return stop;
      }
    }
    return null;
  }

  List<GeoPoint> _slicePolyline(BusRoute route, int startIdx, int endIdx) {
    if (route.polyline.isEmpty) return const <GeoPoint>[];
    final int low = startIdx < endIdx ? startIdx : endIdx;
    final int high = startIdx < endIdx ? endIdx : startIdx;
    final int clampedHigh = (high + 1).clamp(1, route.polyline.length);
    final List<GeoPoint> slice = route.polyline.sublist(low, clampedHigh);
    return startIdx <= endIdx ? slice : slice.reversed.toList(growable: false);
  }

  String _formatTime(DateTime dt) {
    final String hh = dt.hour.toString().padLeft(2, '0');
    final String mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }
}

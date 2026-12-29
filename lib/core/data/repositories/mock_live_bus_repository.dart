import 'dart:async';

import '../../domain/models/bus.dart';
import '../../domain/models/bus_route.dart';
import '../../domain/models/bus_stop.dart';
import '../../domain/models/geo_point.dart';
import '../../domain/repositories/live_bus_repository.dart';
import '../nashik_mock_data.dart';

/// Simulates live bus movement along route polylines every 2.5 seconds.
class MockLiveBusRepository implements LiveBusRepository {
  MockLiveBusRepository({
    this.tickDuration = const Duration(milliseconds: 2500),
  });

  final Duration tickDuration;
  final List<Bus> _buses = List<Bus>.from(NashikMockData.initialBuses);
  int _tickCount = 0;

  @override
  Stream<List<Bus>> watchAllBuses() async* {
    yield List<Bus>.unmodifiable(_buses);
    await for (final _ in Stream<void>.periodic(tickDuration)) {
      _advanceBuses();
      yield List<Bus>.unmodifiable(_buses);
    }
  }

  @override
  Stream<Bus?> watchBusById(String busId) {
    return watchAllBuses().map((buses) {
      for (final Bus bus in buses) {
        if (bus.id == busId) return bus;
      }
      return null;
    });
  }

  @override
  Stream<List<Bus>> watchBusesForRoute(String routeId) {
    return watchAllBuses().map(
      (buses) =>
          buses.where((b) => b.routeId == routeId).toList(growable: false),
    );
  }

  void _advanceBuses() {
    _tickCount++;
    for (int i = 0; i < _buses.length; i++) {
      final Bus bus = _buses[i];
      final BusRoute? route = NashikMockData.routes
          .where((r) => r.id == bus.routeId)
          .firstOrNull;
      if (route == null || route.stopIds.isEmpty) continue;

      final int totalStops = route.stopIds.length;
      final int nextStopIdx = (bus.currentStopIndex + 1) % totalStops;
      final String nextStopId = route.stopIds[nextStopIdx];
      final BusStop? nextStop = NashikMockData.findStop(nextStopId);
      final BusStop? currentStop =
          NashikMockData.findStop(route.stopIds[bus.currentStopIndex]);

      if (nextStop == null || currentStop == null) continue;

      // Interpolate smoothly between current stop and next stop.
      // When _tickCount % 4 == 0, the bus has arrived at nextStop (progress = 1.0).
      final int step = _tickCount % 4;
      final double progress = step == 0 ? 1.0 : step / 4.0;
      final double lat = currentStop.location.latitude +
          (nextStop.location.latitude - currentStop.location.latitude) *
              progress;
      final double lng = currentStop.location.longitude +
          (nextStop.location.longitude - currentStop.location.longitude) *
              progress;

      final int newStopIdx = step == 0 ? nextStopIdx : bus.currentStopIndex;
      final int upcomingIdx = (newStopIdx + 1) % totalStops;
      final String upcomingId = route.stopIds[upcomingIdx];
      final BusStop? upcomingStop = NashikMockData.findStop(upcomingId);
      final int newEta = (4 - (_tickCount % 4)).clamp(1, 6);

      _buses[i] = bus.copyWith(
        location: GeoPoint(lat, lng),
        currentStopIndex: newStopIdx,
        nextStopId: upcomingId,
        nextStopName: upcomingStop?.name ?? bus.nextStopName,
        etaMinutes: newEta,
      );
    }
  }
}

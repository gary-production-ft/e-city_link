import '../../domain/models/arrival.dart';
import '../../domain/models/bus.dart';
import '../../domain/models/bus_route.dart';
import '../../domain/models/bus_stop.dart';
import '../../domain/repositories/stop_repository.dart';
import '../nashik_mock_data.dart';

class MockStopRepository implements StopRepository {
  @override
  Future<List<BusStop>> getStops() async {
    return NashikMockData.stops;
  }

  @override
  Future<BusStop?> getStopById(String id) async {
    return NashikMockData.findStop(id);
  }

  @override
  Future<List<BusStop>> getNearbyStops({int limit = 5}) async {
    return NashikMockData.stops.take(limit).toList(growable: false);
  }

  @override
  Future<List<BusStop>> searchStops(String query) async {
    final String q = query.trim().toLowerCase();
    if (q.isEmpty) return NashikMockData.stops;
    return NashikMockData.stops.where((stop) {
      return stop.name.toLowerCase().contains(q) ||
          stop.area.toLowerCase().contains(q) ||
          stop.code.toLowerCase().contains(q);
    }).toList(growable: false);
  }

  @override
  Future<List<Arrival>> getArrivalsForStop(String stopId) async {
    final BusStop? stop = NashikMockData.findStop(stopId);
    if (stop == null) return const <Arrival>[];

    final List<Arrival> arrivals = <Arrival>[];
    for (int i = 0; i < stop.routeIds.length; i++) {
      final String routeId = stop.routeIds[i];
      final BusRoute? route = NashikMockData.routes
          .where((r) => r.id == routeId)
          .firstOrNull;
      if (route == null) continue;

      final Bus? liveBus = NashikMockData.initialBuses
          .where((b) => b.routeId == routeId)
          .firstOrNull;

      arrivals.add(
        Arrival(
          routeId: route.id,
          routeNumber: route.number,
          destination: route.destination,
          busId: liveBus?.id ?? 'sched-${route.id}',
          etaMinutes: liveBus != null ? liveBus.etaMinutes + (i * 2) : (6 + i * 4),
          isLive: liveBus != null,
          isElectric: route.isElectric,
          status: liveBus?.status ?? NashikMockData.alerts.first.severity,
        ),
      );
    }
    arrivals.sort((a, b) => a.etaMinutes.compareTo(b.etaMinutes));
    return arrivals;
  }
}

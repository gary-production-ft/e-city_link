import '../../domain/models/bus_route.dart';
import '../../domain/repositories/route_repository.dart';
import '../nashik_mock_data.dart';

class MockRouteRepository implements RouteRepository {
  @override
  Future<List<BusRoute>> getRoutes() async {
    return NashikMockData.routes;
  }

  @override
  Future<BusRoute?> getRouteById(String id) async {
    for (final BusRoute route in NashikMockData.routes) {
      if (route.id == id) return route;
    }
    return null;
  }

  @override
  Future<List<BusRoute>> searchRoutes(
    String query, {
    bool electricOnly = false,
  }) async {
    final String q = query.trim().toLowerCase();
    return NashikMockData.routes.where((route) {
      if (electricOnly && !route.isElectric) return false;
      if (q.isEmpty) return true;
      return route.number.toLowerCase().contains(q) ||
          route.name.toLowerCase().contains(q) ||
          route.origin.toLowerCase().contains(q) ||
          route.destination.toLowerCase().contains(q);
    }).toList(growable: false);
  }
}

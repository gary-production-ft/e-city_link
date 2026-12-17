import '../models/bus_route.dart';

abstract class RouteRepository {
  Future<List<BusRoute>> getRoutes();
  Future<BusRoute?> getRouteById(String id);
  Future<List<BusRoute>> searchRoutes(String query, {bool electricOnly = false});
}

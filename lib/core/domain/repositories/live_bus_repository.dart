import '../models/bus.dart';

abstract class LiveBusRepository {
  Stream<List<Bus>> watchAllBuses();
  Stream<Bus?> watchBusById(String busId);
  Stream<List<Bus>> watchBusesForRoute(String routeId);
}

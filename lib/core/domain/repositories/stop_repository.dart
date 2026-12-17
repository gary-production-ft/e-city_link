import '../models/arrival.dart';
import '../models/bus_stop.dart';

abstract class StopRepository {
  Future<List<BusStop>> getStops();
  Future<BusStop?> getStopById(String id);
  Future<List<BusStop>> getNearbyStops({int limit = 5});
  Future<List<BusStop>> searchStops(String query);
  Future<List<Arrival>> getArrivalsForStop(String stopId);
}

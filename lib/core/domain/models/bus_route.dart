import 'geo_point.dart';

/// Represents a Nashik Transit bus route.
class BusRoute {
  const BusRoute({
    required this.id,
    required this.number,
    required this.name,
    required this.origin,
    required this.destination,
    required this.stopIds,
    required this.polyline,
    required this.isElectric,
    required this.frequencyMinutes,
    required this.fareInr,
    required this.operatingHours,
  });

  final String id;
  final String number;
  final String name;
  final String origin;
  final String destination;
  final List<String> stopIds;
  final List<GeoPoint> polyline;
  final bool isElectric;
  final int frequencyMinutes;
  final int fareInr;
  final String operatingHours;
}

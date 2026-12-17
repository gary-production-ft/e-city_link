import 'geo_point.dart';

/// Represents a Nashik Citylink bus stop.
class BusStop {
  const BusStop({
    required this.id,
    required this.code,
    required this.name,
    required this.area,
    required this.location,
    required this.routeIds,
    this.isWheelchairAccessible = true,
    this.hasShelter = true,
    this.hasDigitalDisplay = false,
  });

  final String id;
  final String code;
  final String name;
  final String area;
  final GeoPoint location;
  final List<String> routeIds;
  final bool isWheelchairAccessible;
  final bool hasShelter;
  final bool hasDigitalDisplay;
}

import 'geo_point.dart';

enum JourneySegmentMode { walk, bus }

/// A single walking or transit leg inside a [JourneyPlan].
class JourneySegment {
  const JourneySegment({
    required this.mode,
    required this.instruction,
    required this.durationMinutes,
    required this.polyline,
    this.routeId,
    this.routeNumber,
    this.fromStopName,
    this.toStopName,
    this.stopsCount = 0,
    this.isElectric = false,
  });

  final JourneySegmentMode mode;
  final String instruction;
  final int durationMinutes;
  final List<GeoPoint> polyline;
  final String? routeId;
  final String? routeNumber;
  final String? fromStopName;
  final String? toStopName;
  final int stopsCount;
  final bool isElectric;
}

/// Complete multi-modal itinerary between an origin and destination.
class JourneyPlan {
  const JourneyPlan({
    required this.id,
    required this.originName,
    required this.destinationName,
    required this.departureTimeLabel,
    required this.arrivalTimeLabel,
    required this.totalDurationMinutes,
    required this.walkingMinutes,
    required this.transfers,
    required this.totalFareInr,
    required this.segments,
  });

  final String id;
  final String originName;
  final String destinationName;
  final String departureTimeLabel;
  final String arrivalTimeLabel;
  final int totalDurationMinutes;
  final int walkingMinutes;
  final int transfers;
  final int totalFareInr;
  final List<JourneySegment> segments;
}

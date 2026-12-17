import '../../../shared/widgets/status_chip.dart';

/// Upcoming arrival at a bus stop.
class Arrival {
  const Arrival({
    required this.routeId,
    required this.routeNumber,
    required this.destination,
    required this.busId,
    required this.etaMinutes,
    required this.isLive,
    required this.isElectric,
    required this.status,
  });

  final String routeId;
  final String routeNumber;
  final String destination;
  final String busId;
  final int etaMinutes;
  final bool isLive;
  final bool isElectric;
  final TransitStatus status;
}

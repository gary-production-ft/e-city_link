import '../../../shared/widgets/status_chip.dart';
import 'geo_point.dart';

/// Live vehicle state for a Nashik Transit bus.
class Bus {
  const Bus({
    required this.id,
    required this.routeId,
    required this.routeNumber,
    required this.vehicleNumber,
    required this.operatorName,
    required this.isElectric,
    required this.isVerified,
    required this.hasAc,
    required this.capacityPercent,
    required this.location,
    required this.currentStopIndex,
    required this.nextStopId,
    required this.nextStopName,
    required this.etaMinutes,
    required this.status,
  });

  final String id;
  final String routeId;
  final String routeNumber;
  final String vehicleNumber;
  final String operatorName;
  final bool isElectric;
  final bool isVerified;
  final bool hasAc;
  final int capacityPercent;
  final GeoPoint location;
  final int currentStopIndex;
  final String nextStopId;
  final String nextStopName;
  final int etaMinutes;
  final TransitStatus status;

  Bus copyWith({
    GeoPoint? location,
    int? currentStopIndex,
    String? nextStopId,
    String? nextStopName,
    int? etaMinutes,
    TransitStatus? status,
  }) {
    return Bus(
      id: id,
      routeId: routeId,
      routeNumber: routeNumber,
      vehicleNumber: vehicleNumber,
      operatorName: operatorName,
      isElectric: isElectric,
      isVerified: isVerified,
      hasAc: hasAc,
      capacityPercent: capacityPercent,
      location: location ?? this.location,
      currentStopIndex: currentStopIndex ?? this.currentStopIndex,
      nextStopId: nextStopId ?? this.nextStopId,
      nextStopName: nextStopName ?? this.nextStopName,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      status: status ?? this.status,
    );
  }
}

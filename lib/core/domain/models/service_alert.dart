import '../../../shared/widgets/status_chip.dart';

/// Network-wide or route-specific passenger service alert.
class ServiceAlert {
  const ServiceAlert({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.affectedRouteIds,
    required this.updatedLabel,
  });

  final String id;
  final String title;
  final String description;
  final TransitStatus severity;
  final List<String> affectedRouteIds;
  final String updatedLabel;
}

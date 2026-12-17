import 'package:flutter/widgets.dart';

import '../../../core/domain/models/models.dart';
import 'flutter_map_transit_view.dart';

/// Map-provider-agnostic polyline definition.
class TransitMapPolyline {
  const TransitMapPolyline({
    required this.points,
    this.isDashed = false,
    this.strokeWidth = 5.0,
  });

  final List<GeoPoint> points;
  final bool isDashed;
  final double strokeWidth;
}

/// Abstract map widget interface so the underlying map SDK (currently
/// [FlutterMapTransitView]) can be swapped to Google Maps or Mapbox without
/// modifying any feature screen.
abstract class TransitMapView extends StatelessWidget {
  const TransitMapView({
    required this.center,
    this.zoom = 13.0,
    this.polylines = const <TransitMapPolyline>[],
    this.stops = const <BusStop>[],
    this.buses = const <Bus>[],
    this.selectedBusId,
    this.selectedStopId,
    this.onStopTap,
    this.onBusTap,
    this.interactive = true,
    super.key,
  });

  /// Factory constructor returning the active map implementation.
  const factory TransitMapView.standard({
    required GeoPoint center,
    double zoom,
    List<TransitMapPolyline> polylines,
    List<BusStop> stops,
    List<Bus> buses,
    String? selectedBusId,
    String? selectedStopId,
    ValueChanged<BusStop>? onStopTap,
    ValueChanged<Bus>? onBusTap,
    bool interactive,
    Key? key,
  }) = FlutterMapTransitView;

  final GeoPoint center;
  final double zoom;
  final List<TransitMapPolyline> polylines;
  final List<BusStop> stops;
  final List<Bus> buses;
  final String? selectedBusId;
  final String? selectedStopId;
  final ValueChanged<BusStop>? onStopTap;
  final ValueChanged<Bus>? onBusTap;
  final bool interactive;
}

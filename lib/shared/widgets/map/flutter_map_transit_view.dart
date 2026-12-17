import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/design_system/app_colors.dart';
import '../../../core/design_system/app_elevation.dart';
import '../../../core/design_system/app_radius.dart';
import '../../../core/design_system/app_spacing.dart';
import '../../../core/domain/models/models.dart';
import '../../../core/theme/app_typography.dart';
import 'transit_map_view.dart';

/// OpenStreetMap-backed [TransitMapView] implementation using `flutter_map`.
class FlutterMapTransitView extends TransitMapView {
  const FlutterMapTransitView({
    required super.center,
    super.zoom = 13.0,
    super.polylines = const <TransitMapPolyline>[],
    super.stops = const <BusStop>[],
    super.buses = const <Bus>[],
    super.selectedBusId,
    super.selectedStopId,
    super.onStopTap,
    super.onBusTap,
    super.interactive = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color routeColor =
        isDark ? AppColors.darkPrimary : AppColors.godavariTeal;

    return FlutterMap(
      options: MapOptions(
        initialCenter: LatLng(center.latitude, center.longitude),
        initialZoom: zoom,
        interactionOptions: InteractionOptions(
          flags: interactive ? InteractiveFlag.all : InteractiveFlag.none,
        ),
      ),
      children: <Widget>[
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'in.nashiktransit.app',
          tileBuilder: (context, tileWidget, tile) {
            return ColorFiltered(
              colorFilter: ColorFilter.matrix(
                isDark ? _darkMapMatrix : _lightNeutralMatrix,
              ),
              child: tileWidget,
            );
          },
        ),
        if (polylines.isNotEmpty)
          PolylineLayer(
            polylines: polylines
                .map(
                  (p) => Polyline(
                    points: p.points
                        .map((pt) => LatLng(pt.latitude, pt.longitude))
                        .toList(growable: false),
                    color: p.isDashed
                        ? routeColor.withValues(alpha: 0.65)
                        : routeColor,
                    strokeWidth: p.strokeWidth,
                  ),
                )
                .toList(growable: false),
          ),
        if (stops.isNotEmpty)
          MarkerLayer(
            markers: stops.map((stop) {
              final bool isSelected = stop.id == selectedStopId;
              return Marker(
                point: LatLng(
                  stop.location.latitude,
                  stop.location.longitude,
                ),
                width: isSelected ? 34 : 26,
                height: isSelected ? 34 : 26,
                child: GestureDetector(
                  onTap: onStopTap != null ? () => onStopTap!(stop) : null,
                  child: Semantics(
                    label: 'Bus stop ${stop.name}',
                    button: onStopTap != null,
                    child: _StopMarkerPin(
                      isSelected: isSelected,
                      routeColor: routeColor,
                    ),
                  ),
                ),
              );
            }).toList(growable: false),
          ),
        if (buses.isNotEmpty)
          MarkerLayer(
            markers: buses.map((bus) {
              final bool isSelected = bus.id == selectedBusId;
              return Marker(
                point: LatLng(bus.location.latitude, bus.location.longitude),
                width: 82,
                height: 36,
                child: GestureDetector(
                  onTap: onBusTap != null ? () => onBusTap!(bus) : null,
                  child: Semantics(
                    label: 'Bus ${bus.routeNumber}, ${bus.etaMinutes} min',
                    button: onBusTap != null,
                    child: _BusMarkerPill(
                      bus: bus,
                      isSelected: isSelected,
                    ),
                  ),
                ),
              );
            }).toList(growable: false),
          ),
      ],
    );
  }
}

class _StopMarkerPin extends StatelessWidget {
  const _StopMarkerPin({
    required this.isSelected,
    required this.routeColor,
  });

  final bool isSelected;
  final Color routeColor;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isSelected
            ? routeColor
            : (isDark ? AppColors.darkSurface : AppColors.white),
        shape: BoxShape.circle,
        border: Border.all(
          color: routeColor,
          width: isSelected ? 3 : 2.2,
        ),
        boxShadow: AppElevation.softCardShadow(isDark: isDark),
      ),
      child: Center(
        child: Container(
          width: isSelected ? 8 : 6,
          height: isSelected ? 8 : 6,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.white : routeColor,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _BusMarkerPill extends StatelessWidget {
  const _BusMarkerPill({
    required this.bus,
    required this.isSelected,
  });

  final Bus bus;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color bg = isSelected
        ? AppColors.forestCanopy
        : (isDark ? AppColors.darkPrimary : AppColors.godavariTeal);
    final Color fg = isSelected
        ? AppColors.white
        : (isDark ? AppColors.darkOnPrimary : AppColors.white);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.pill > 0
            ? const BorderRadius.all(Radius.circular(AppRadius.pill))
            : null,
        border: Border.all(
          color: AppColors.white,
          width: isSelected ? 2.5 : 1.5,
        ),
        boxShadow: AppElevation.softCardShadow(isDark: isDark),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 4,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              bus.isElectric ? LucideIcons.zap : LucideIcons.bus,
              size: 13,
              color: fg,
            ),
            const SizedBox(width: 4),
            Text(
              bus.routeNumber,
              style: AppTypography.tabularNumeric(
                theme.textTheme.labelMedium,
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const List<double> _lightNeutralMatrix = <double>[
  0.88, 0.08, 0.04, 0, 12,
  0.04, 0.90, 0.06, 0, 10,
  0.04, 0.08, 0.86, 0, 6,
  0, 0, 0, 1, 0,
];

const List<double> _darkMapMatrix = <double>[
  -0.75, 0, 0, 0, 225,
  0, -0.70, 0, 0, 230,
  0, 0, -0.72, 0, 225,
  0, 0, 0, 1, 0,
];

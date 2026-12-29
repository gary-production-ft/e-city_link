import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/data/nashik_mock_data.dart';
import '../../../core/design_system/app_radius.dart';
import '../../../core/design_system/app_spacing.dart';
import '../../../core/domain/models/models.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/providers/transit_providers.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/map/transit_map_view.dart';
import '../../../shared/widgets/widgets.dart';

class LiveMapScreen extends ConsumerStatefulWidget {
  const LiveMapScreen({super.key});

  @override
  ConsumerState<LiveMapScreen> createState() => _LiveMapScreenState();
}

class _LiveMapScreenState extends ConsumerState<LiveMapScreen> {
  String? _selectedBusId;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<List<Bus>> busesAsync = ref.watch(liveBusesProvider);
    final AsyncValue<List<BusRoute>> routesAsync = ref.watch(routesProvider);
    final AsyncValue<List<BusStop>> stopsAsync = ref.watch(stopsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navLiveMap),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: Chip(
              label: Text(l10n.demoBadge),
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
      body: busesAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.pagePadding),
          child: SkeletonLoader(height: 360),
        ),
        error: (_, __) => ErrorState(
          title: l10n.errorGenericTitle,
          message: l10n.errorGenericMessage,
          retryLabel: l10n.actionRetry,
          onRetry: () => ref.invalidate(liveBusesProvider),
        ),
        data: (buses) {
          if (buses.isEmpty) {
            return EmptyState(
              title: l10n.homeUpcomingBuses,
              message: l10n.routesEmptyMessage,
            );
          }

          final Bus selectedBus = buses.firstWhere(
            (b) => b.id == _selectedBusId,
            orElse: () => buses.first,
          );

          final List<BusRoute> routes =
              routesAsync.valueOrNull ?? const <BusRoute>[];
          final BusRoute? selectedRoute = routes
              .where((r) => r.id == selectedBus.routeId)
              .firstOrNull;
          final List<BusStop> allStops =
              stopsAsync.valueOrNull ?? const <BusStop>[];
          final List<BusStop> routeStops = selectedRoute == null
              ? const <BusStop>[]
              : selectedRoute.stopIds
                  .map((id) => allStops.where((s) => s.id == id).firstOrNull)
                  .whereType<BusStop>()
                  .toList(growable: false);

          final int totalStops =
              selectedRoute?.stopIds.length ?? 1;
          final double progress =
              ((selectedBus.currentStopIndex + 1) / totalStops).clamp(0.05, 1.0);

          return Stack(
            children: <Widget>[
              Positioned.fill(
                child: TransitMapView.standard(
                  center: selectedBus.location,
                  polylines: selectedRoute == null
                      ? const <TransitMapPolyline>[]
                      : <TransitMapPolyline>[
                          TransitMapPolyline(points: selectedRoute.polyline),
                        ],
                  stops: routeStops,
                  buses: buses,
                  selectedBusId: selectedBus.id,
                  onBusTap: (bus) => setState(() => _selectedBusId = bus.id),
                  onStopTap: (stop) => context.pushNamed(
                    AppRoutes.stopDetailsName,
                    pathParameters: <String, String>{'stopId': stop.id},
                  ),
                ),
              ),
              DraggableScrollableSheet(
                initialChildSize: 0.34,
                minChildSize: 0.18,
                maxChildSize: 0.72,
                builder: (context, scrollController) {
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppRadius.cardLg),
                      ),
                      border: Border(
                        top: BorderSide(
                          color: theme.colorScheme.outline.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      children: <Widget>[
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.outline,
                              borderRadius: const BorderRadius.all(
                                Radius.circular(AppRadius.pill),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),

                        // Switch active bus
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: buses.map((bus) {
                              final bool selected = bus.id == selectedBus.id;
                              return Padding(
                                padding: const EdgeInsets.only(
                                  right: AppSpacing.sm,
                                ),
                                child: ChoiceChip(
                                  label: Text(bus.routeNumber),
                                  selected: selected,
                                  onSelected: (_) => setState(
                                    () => _selectedBusId = bus.id,
                                  ),
                                ),
                              );
                            }).toList(growable: false),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Primary Bus Header
                        Row(
                          children: <Widget>[
                            RouteNumberBadge(routeNumber: selectedBus.routeNumber),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    selectedRoute?.name ??
                                        'Route ${selectedBus.routeNumber}',
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Wrap(
                                    spacing: AppSpacing.xs,
                                    children: <Widget>[
                                      StatusChip(
                                        label: _statusText(
                                          l10n,
                                          selectedBus.status,
                                        ),
                                        status: selectedBus.status,
                                      ),
                                      if (selectedBus.isElectric)
                                        StatusChip(
                                          label: l10n.routeElectricBadge,
                                          status: TransitStatus.success,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            ETAIndicator(minutes: selectedBus.etaMinutes),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Next Stop Card
                        InfoCard(
                          icon: LucideIcons.mapPin,
                          title: l10n.liveNextStop,
                          message: selectedBus.nextStopName,
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Route Progress Bar
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              l10n.liveRouteProgress,
                              style: theme.textTheme.labelLarge,
                            ),
                            Text(
                              '${selectedBus.currentStopIndex + 1}/$totalStops',
                              style: AppTypography.tabularNumeric(
                                theme.textTheme.labelMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        ClipRRect(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(AppRadius.pill),
                          ),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // Verified Vehicle Details
                        SectionHeader(title: l10n.liveVehicleDetails),
                        const SizedBox(height: AppSpacing.sm),
                        AppCard(
                          child: Column(
                            children: <Widget>[
                              _VehicleDetailRow(
                                label: l10n.liveVehicleNumber,
                                value: selectedBus.vehicleNumber,
                                trailingIcon: selectedBus.isVerified
                                    ? LucideIcons.badgeCheck
                                    : null,
                              ),
                              const Divider(height: AppSpacing.md),
                              _VehicleDetailRow(
                                label: l10n.liveOperator,
                                value: selectedBus.operatorName,
                              ),
                              const Divider(height: AppSpacing.md),
                              _VehicleDetailRow(
                                label: l10n.liveOccupancy,
                                value: '${selectedBus.capacityPercent}%',
                              ),
                              const Divider(height: AppSpacing.md),
                              _VehicleDetailRow(
                                label: l10n.liveAcStatus,
                                value: selectedBus.hasAc
                                    ? l10n.liveYes
                                    : l10n.liveNo,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SecondaryButton(
                          label: l10n.stopLiveArrivals,
                          icon: LucideIcons.mapPin,
                          expand: true,
                          onPressed: () => context.pushNamed(
                            AppRoutes.stopDetailsName,
                            pathParameters: <String, String>{
                              'stopId': selectedBus.nextStopId.isNotEmpty
                                  ? selectedBus.nextStopId
                                  : NashikMockData.stops.first.id,
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  String _statusText(AppLocalizations l10n, TransitStatus status) {
    switch (status) {
      case TransitStatus.success:
        return l10n.statusOnTime;
      case TransitStatus.warning:
        return l10n.statusDelayed;
      case TransitStatus.alert:
        return l10n.statusDisrupted;
    }
  }
}

class _VehicleDetailRow extends StatelessWidget {
  const _VehicleDetailRow({
    required this.label,
    required this.value,
    this.trailingIcon,
  });

  final String label;
  final String value;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(label, style: theme.textTheme.bodyMedium),
        ),
        Text(
          value,
          style: AppTypography.tabularNumeric(theme.textTheme.titleMedium),
        ),
        if (trailingIcon != null) ...<Widget>[
          const SizedBox(width: AppSpacing.xs),
          Icon(trailingIcon, size: 18, color: theme.colorScheme.primary),
        ],
      ],
    );
  }
}

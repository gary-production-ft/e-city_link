import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/design_system/app_radius.dart';
import '../../../core/design_system/app_spacing.dart';
import '../../../core/domain/models/models.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/providers/preferences_providers.dart';
import '../../../core/providers/transit_providers.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/map/transit_map_view.dart';
import '../../../shared/widgets/widgets.dart';

class RouteDetailsScreen extends ConsumerWidget {
  const RouteDetailsScreen({
    required this.routeId,
    super.key,
  });

  final String routeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<BusRoute?> routeAsync = ref.watch(routeByIdProvider(routeId));
    final AsyncValue<List<BusStop>> stopsAsync = ref.watch(stopsProvider);
    final AsyncValue<List<Bus>> busesAsync =
        ref.watch(routeLiveBusesProvider(routeId));
    final Set<String> favourites = ref.watch(favoriteRoutesProvider);
    final bool isFav = favourites.contains(routeId);

    return Scaffold(
      appBar: AppBar(
        title: Text('Route $routeId'),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.routesFilterFavourites,
            icon: Icon(
              LucideIcons.heart,
              color: isFav
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
            onPressed: () =>
                ref.read(favoriteRoutesProvider.notifier).toggle(routeId),
          ),
        ],
      ),
      body: routeAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.pagePadding),
          child: SkeletonLoader(height: 220),
        ),
        error: (_, __) => ErrorState(
          title: l10n.errorGenericTitle,
          message: l10n.errorGenericMessage,
          retryLabel: l10n.actionRetry,
          onRetry: () => ref.invalidate(routeByIdProvider(routeId)),
        ),
        data: (route) {
          if (route == null) {
            return EmptyState(
              title: l10n.routesEmptyTitle,
              message: l10n.routesEmptyMessage,
            );
          }

          final List<BusStop> allStops = stopsAsync.valueOrNull ?? const <BusStop>[];
          final List<BusStop> routeStops = route.stopIds
              .map((id) => allStops.where((s) => s.id == id).firstOrNull)
              .whereType<BusStop>()
              .toList(growable: false);
          final List<Bus> liveBuses = busesAsync.valueOrNull ?? const <Bus>[];

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            children: <Widget>[
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        RouteNumberBadge(routeNumber: route.number),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            route.name,
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: <Widget>[
                        if (route.isElectric)
                          StatusChip(
                            label: l10n.routeElectricBadge,
                            status: TransitStatus.success,
                          ),
                        Chip(
                          label: Text(
                            l10n.routeFrequency(route.frequencyMinutes),
                            style: AppTypography.tabularNumeric(
                              theme.textTheme.labelMedium,
                            ),
                          ),
                        ),
                        Chip(
                          label: Text(
                            l10n.routeFare(route.fareInr),
                            style: AppTypography.tabularNumeric(
                              theme.textTheme.labelMedium,
                            ),
                          ),
                        ),
                        Chip(
                          label: Text(
                            l10n.routeStopsCount(route.stopIds.length),
                            style: AppTypography.tabularNumeric(
                              theme.textTheme.labelMedium,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PrimaryButton(
                      label: l10n.routeTrackLive,
                      icon: LucideIcons.radio,
                      expand: true,
                      onPressed: () => context.goNamed(AppRoutes.liveMapName),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Mini Map
              ClipRRect(
                borderRadius: AppRadius.cardBorder,
                child: SizedBox(
                  height: 200,
                  child: TransitMapView.standard(
                    center: route.polyline.isNotEmpty
                        ? route.polyline[route.polyline.length ~/ 2]
                        : const GeoPoint(19.9975, 73.7898),
                    zoom: 12.2,
                    polylines: <TransitMapPolyline>[
                      TransitMapPolyline(points: route.polyline),
                    ],
                    stops: routeStops,
                    buses: liveBuses,
                    interactive: false,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              SectionHeader(title: l10n.routeStopsCount(routeStops.length)),
              const SizedBox(height: AppSpacing.sm),
              ...List<Widget>.generate(routeStops.length, (index) {
                final BusStop stop = routeStops[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppCard(
                    onTap: () => context.pushNamed(
                      AppRoutes.stopDetailsName,
                      pathParameters: <String, String>{'stopId': stop.id},
                    ),
                    child: Row(
                      children: <Widget>[
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: theme.colorScheme.primary
                              .withValues(alpha: 0.14),
                          child: Text(
                            '${index + 1}',
                            style: AppTypography.tabularNumeric(
                              theme.textTheme.labelMedium,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(stop.name, style: theme.textTheme.titleMedium),
                              Text(
                                '${stop.area} • ${stop.code}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          LucideIcons.chevronRight,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

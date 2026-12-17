import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/design_system/app_spacing.dart';
import '../../../core/domain/models/models.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/providers/preferences_providers.dart';
import '../../../core/providers/transit_providers.dart';
import '../../../core/routing/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

class StopDetailsScreen extends ConsumerWidget {
  const StopDetailsScreen({
    required this.stopId,
    super.key,
  });

  final String stopId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<BusStop?> stopAsync = ref.watch(stopByIdProvider(stopId));
    final AsyncValue<List<Arrival>> arrivalsAsync =
        ref.watch(stopArrivalsProvider(stopId));
    final Set<String> favStops = ref.watch(favoriteStopsProvider);
    final bool isFav = favStops.contains(stopId);

    return Scaffold(
      appBar: AppBar(
        title: Text(stopAsync.valueOrNull?.name ?? 'Stop $stopId'),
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
                ref.read(favoriteStopsProvider.notifier).toggle(stopId),
          ),
        ],
      ),
      body: stopAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.pagePadding),
          child: SkeletonLoader(height: 200),
        ),
        error: (_, __) => ErrorState(
          title: l10n.errorGenericTitle,
          message: l10n.errorGenericMessage,
          retryLabel: l10n.actionRetry,
          onRetry: () => ref.invalidate(stopByIdProvider(stopId)),
        ),
        data: (stop) {
          if (stop == null) {
            return EmptyState(
              title: l10n.errorGenericTitle,
              message: l10n.routesEmptyMessage,
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(stopArrivalsProvider(stopId)),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              children: <Widget>[
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(stop.name, style: theme.textTheme.headlineMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${stop.area} • ${l10n.stopCodeLabel(stop.code)}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                SectionHeader(title: l10n.stopRoutesServing),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: stop.routeIds.map((routeId) {
                    return InkWell(
                      onTap: () => context.pushNamed(
                        AppRoutes.routeDetailsName,
                        pathParameters: <String, String>{'routeId': routeId},
                      ),
                      child: RouteNumberBadge(routeNumber: routeId),
                    );
                  }).toList(growable: false),
                ),
                const SizedBox(height: AppSpacing.lg),

                SectionHeader(title: l10n.stopLiveArrivals),
                const SizedBox(height: AppSpacing.sm),
                arrivalsAsync.when(
                  loading: () => const SkeletonLoader(height: 120),
                  error: (_, __) => ErrorState(
                    title: l10n.errorGenericTitle,
                    message: l10n.errorGenericMessage,
                    retryLabel: l10n.actionRetry,
                    onRetry: () => ref.invalidate(stopArrivalsProvider(stopId)),
                  ),
                  data: (arrivals) {
                    if (arrivals.isEmpty) {
                      return EmptyState(
                        title: l10n.stopLiveArrivals,
                        message: l10n.routesEmptyMessage,
                      );
                    }
                    return Column(
                      children: arrivals.map((arrival) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: AppCard(
                            onTap: () => context.pushNamed(
                              AppRoutes.routeDetailsName,
                              pathParameters: <String, String>{
                                'routeId': arrival.routeId,
                              },
                            ),
                            child: Row(
                              children: <Widget>[
                                RouteNumberBadge(
                                  routeNumber: arrival.routeNumber,
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        arrival.destination,
                                        style: theme.textTheme.titleMedium,
                                      ),
                                      if (arrival.isElectric) ...<Widget>[
                                        const SizedBox(height: AppSpacing.xs),
                                        StatusChip(
                                          label: l10n.routeElectricBadge,
                                          status: TransitStatus.success,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                ETAIndicator(
                                  minutes: arrival.etaMinutes,
                                  isLive: arrival.isLive,
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(growable: false),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.lg),

                SectionHeader(title: l10n.stopAccessibility),
                const SizedBox(height: AppSpacing.sm),
                AppCard(
                  child: Column(
                    children: <Widget>[
                      _AccessibilityRow(
                        icon: LucideIcons.accessibility,
                        label: l10n.stopWheelchair,
                        available: stop.isWheelchairAccessible,
                      ),
                      const Divider(height: AppSpacing.md),
                      _AccessibilityRow(
                        icon: LucideIcons.umbrella,
                        label: l10n.stopShelter,
                        available: stop.hasShelter,
                      ),
                      const Divider(height: AppSpacing.md),
                      _AccessibilityRow(
                        icon: LucideIcons.monitor,
                        label: l10n.stopDigitalBoard,
                        available: stop.hasDigitalDisplay,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AccessibilityRow extends StatelessWidget {
  const _AccessibilityRow({
    required this.icon,
    required this.label,
    required this.available,
  });

  final IconData icon;
  final String label;
  final bool available;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      children: <Widget>[
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
        Icon(
          available ? LucideIcons.checkCircle2 : LucideIcons.minusCircle,
          size: 20,
          color: available
              ? theme.colorScheme.primary
              : theme.colorScheme.onSurfaceVariant,
        ),
      ],
    );
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/design_system/app_colors.dart';
import '../../../core/design_system/app_spacing.dart';
import '../../../core/domain/models/models.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/providers/transit_providers.dart';
import '../../../core/routing/app_routes.dart';
import '../../../shared/widgets/widgets.dart';
import '../../assistant/presentation/assistant_sheet.dart';
import '../../assistant/presentation/widgets/liquid_glass_mic_orb.dart';
import '../../assistant/providers/assistant_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting(AppLocalizations l10n) {
    final int hour = DateTime.now().hour;
    if (hour < 12) return l10n.homeGreetingMorning;
    if (hour < 17) return l10n.homeGreetingAfternoon;
    return l10n.homeGreetingEvening;
  }

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(nearbyStopsProvider);
    ref.invalidate(alertsProvider);
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<List<BusStop>> nearbyAsync = ref.watch(nearbyStopsProvider);
    final AsyncValue<List<Bus>> busesAsync = ref.watch(liveBusesProvider);
    final AsyncValue<List<ServiceAlert>> alertsAsync = ref.watch(alertsProvider);
    final AssistantState aiState = ref.watch(assistantControllerProvider);

    return Scaffold(
      floatingActionButton: LiquidGlassMicOrb(
        state: aiState.orbState,
        soundLevel: aiState.soundLevel,
        onTap: () => showCityLinkAiSheet(context),
      ),
      appBar: AppBar(
        title: const BrandLogo(size: 32, showWordmark: true),
        actions: <Widget>[
          IconButton(
            icon: const Icon(LucideIcons.bell),
            tooltip: l10n.homeQuickAlerts,
            onPressed: () => context.pushNamed(AppRoutes.alertsName),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: <Widget>[
            Text(
              _greeting(l10n),
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.md),

            // Prominent Search Bar -> Route Discovery
            AppCard(
              onTap: () => context.pushNamed(AppRoutes.routesName),
              child: Row(
                children: <Widget>[
                  Icon(
                    LucideIcons.search,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      l10n.homeSearchHint,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Quick-action shortcuts
            Row(
              children: <Widget>[
                Expanded(
                  child: _QuickActionTile(
                    icon: LucideIcons.navigation,
                    label: l10n.homeQuickPlan,
                    onTap: () => context.goNamed(AppRoutes.planName),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _QuickActionTile(
                    icon: LucideIcons.bus,
                    label: l10n.homeQuickRoutes,
                    onTap: () => context.pushNamed(AppRoutes.routesName),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _QuickActionTile(
                    icon: LucideIcons.map,
                    label: l10n.homeQuickLiveMap,
                    onTap: () => context.goNamed(AppRoutes.liveMapName),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _QuickActionTile(
                    icon: LucideIcons.alertTriangle,
                    label: l10n.homeQuickAlerts,
                    onTap: () => context.pushNamed(AppRoutes.alertsName),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Nearby Stops
            SectionHeader(
              title: l10n.homeNearbyStops,
              actionLabel: l10n.actionViewAll,
              onActionTap: () => context.pushNamed(
                AppRoutes.stopDetailsName,
                pathParameters: const <String, String>{'stopId': 'cbs'},
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            nearbyAsync.when(
              loading: () => const Column(
                children: <Widget>[
                  SkeletonLoader(height: 68),
                  SizedBox(height: AppSpacing.sm),
                  SkeletonLoader(height: 68),
                ],
              ),
              error: (_, __) => ErrorState(
                title: l10n.errorGenericTitle,
                message: l10n.errorGenericMessage,
                retryLabel: l10n.actionRetry,
                onRetry: () => ref.invalidate(nearbyStopsProvider),
              ),
              data: (stops) {
                if (stops.isEmpty) {
                  return EmptyState(
                    title: l10n.homeNearbyStops,
                    message: l10n.routesEmptyMessage,
                  );
                }
                return Column(
                  children: stops.map((stop) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: AppCard(
                        onTap: () => context.pushNamed(
                          AppRoutes.stopDetailsName,
                          pathParameters: <String, String>{'stopId': stop.id},
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              LucideIcons.mapPin,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    stop.name,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  Text(
                                    '${stop.area} • ${stop.code}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            if (stop.routeIds.isNotEmpty)
                              RouteNumberBadge(
                                routeNumber: stop.routeIds.first,
                                compact: true,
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

            // Upcoming Live Buses
            SectionHeader(
              title: l10n.homeUpcomingBuses,
              actionLabel: l10n.homeQuickLiveMap,
              onActionTap: () => context.goNamed(AppRoutes.liveMapName),
            ),
            const SizedBox(height: AppSpacing.sm),
            busesAsync.when(
              loading: () => const SkeletonLoader(height: 84),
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
                return Column(
                  children: buses.take(3).map((bus) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: AppCard(
                        onTap: () => context.goNamed(AppRoutes.liveMapName),
                        child: Row(
                          children: <Widget>[
                            RouteNumberBadge(routeNumber: bus.routeNumber),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    bus.nextStopName,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Wrap(
                                    spacing: AppSpacing.xs,
                                    runSpacing: AppSpacing.xs,
                                    children: <Widget>[
                                      StatusChip(
                                        label: _statusLabel(l10n, bus.status),
                                        status: bus.status,
                                      ),
                                      if (bus.isElectric)
                                        StatusChip(
                                          label: l10n.routeElectricBadge,
                                          status: TransitStatus.success,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            ETAIndicator(minutes: bus.etaMinutes),
                          ],
                        ),
                      ),
                    );
                  }).toList(growable: false),
                );
              },
            ),
            const SizedBox(height: AppSpacing.lg),

            // Service Alerts
            SectionHeader(
              title: l10n.homeServiceAlerts,
              actionLabel: l10n.actionViewAll,
              onActionTap: () => context.pushNamed(AppRoutes.alertsName),
            ),
            const SizedBox(height: AppSpacing.sm),
            alertsAsync.when(
              loading: () => const SkeletonLoader(height: 84),
              error: (_, __) => ErrorState(
                title: l10n.errorGenericTitle,
                message: l10n.errorGenericMessage,
                retryLabel: l10n.actionRetry,
                onRetry: () => ref.invalidate(alertsProvider),
              ),
              data: (alerts) {
                if (alerts.isEmpty) {
                  return const SizedBox.shrink();
                }
                final ServiceAlert first = alerts.first;
                return InfoCard(
                  icon: LucideIcons.alertTriangle,
                  title: first.title,
                  message: first.description,
                );
              },
            ),

            if (kDebugMode) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              SecondaryButton(
                label: l10n.actionOpenShowcase,
                icon: LucideIcons.palette,
                expand: true,
                onPressed: () =>
                    context.pushNamed(AppRoutes.designShowcaseName),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _statusLabel(AppLocalizations l10n, TransitStatus status) {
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

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.md,
      ),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            icon,
            size: 22,
            color: isDark ? AppColors.darkPrimary : AppColors.godavariTeal,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: theme.textTheme.labelMedium,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

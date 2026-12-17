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

class SavedRoutesScreen extends ConsumerWidget {
  const SavedRoutesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = context.l10n;
    final Set<String> favRouteIds = ref.watch(favoriteRoutesProvider);
    final Set<String> favStopIds = ref.watch(favoriteStopsProvider);
    final List<BusRoute> allRoutes =
        ref.watch(routesProvider).valueOrNull ?? const <BusRoute>[];
    final List<BusStop> allStops =
        ref.watch(stopsProvider).valueOrNull ?? const <BusStop>[];

    final List<BusRoute> favRoutes = allRoutes
        .where((r) => favRouteIds.contains(r.id))
        .toList(growable: false);
    final List<BusStop> favStops = allStops
        .where((s) => favStopIds.contains(s.id))
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.savedFavouritesTitle)),
      body: (favRoutes.isEmpty && favStops.isEmpty)
          ? EmptyState(
              title: l10n.savedFavouritesTitle,
              message: l10n.routesEmptyMessage,
              icon: LucideIcons.bookmark,
            )
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              children: <Widget>[
                if (favRoutes.isNotEmpty) ...<Widget>[
                  SectionHeader(title: l10n.navRoutes),
                  const SizedBox(height: AppSpacing.sm),
                  ...favRoutes.map((route) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: AppCard(
                        onTap: () => context.pushNamed(
                          AppRoutes.routeDetailsName,
                          pathParameters: <String, String>{'routeId': route.id},
                        ),
                        child: Row(
                          children: <Widget>[
                            RouteNumberBadge(routeNumber: route.number),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                route.name,
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            IconButton(
                              tooltip: l10n.routesFilterFavourites,
                              icon: Icon(
                                LucideIcons.heart,
                                color: theme.colorScheme.primary,
                              ),
                              onPressed: () => ref
                                  .read(favoriteRoutesProvider.notifier)
                                  .toggle(route.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: AppSpacing.lg),
                ],
                if (favStops.isNotEmpty) ...<Widget>[
                  SectionHeader(title: l10n.homeNearbyStops),
                  const SizedBox(height: AppSpacing.sm),
                  ...favStops.map((stop) {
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
                            IconButton(
                              tooltip: l10n.routesFilterFavourites,
                              icon: Icon(
                                LucideIcons.heart,
                                color: theme.colorScheme.primary,
                              ),
                              onPressed: () => ref
                                  .read(favoriteStopsProvider.notifier)
                                  .toggle(stop.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ],
            ),
    );
  }
}

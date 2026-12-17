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
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/widgets.dart';

enum _RouteFilter { all, electric, favourites }

class RouteDiscoveryScreen extends ConsumerStatefulWidget {
  const RouteDiscoveryScreen({super.key});

  @override
  ConsumerState<RouteDiscoveryScreen> createState() =>
      _RouteDiscoveryScreenState();
}

class _RouteDiscoveryScreenState extends ConsumerState<RouteDiscoveryScreen> {
  final TextEditingController _searchController = TextEditingController();
  _RouteFilter _filter = _RouteFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<List<BusRoute>> routesAsync = ref.watch(routesProvider);
    final Set<String> favourites = ref.watch(favoriteRoutesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.routesTitle)),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pagePadding,
              AppSpacing.sm,
              AppSpacing.pagePadding,
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppTextField(
                  label: l10n.actionSearch,
                  controller: _searchController,
                  hintText: l10n.routesSearchHint,
                  prefixIcon: const Icon(LucideIcons.search, size: 18),
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    ChoiceChip(
                      label: Text(l10n.routesFilterAll),
                      selected: _filter == _RouteFilter.all,
                      onSelected: (_) =>
                          setState(() => _filter = _RouteFilter.all),
                    ),
                    ChoiceChip(
                      label: Text(l10n.routesFilterElectric),
                      selected: _filter == _RouteFilter.electric,
                      onSelected: (_) =>
                          setState(() => _filter = _RouteFilter.electric),
                    ),
                    ChoiceChip(
                      label: Text(l10n.routesFilterFavourites),
                      selected: _filter == _RouteFilter.favourites,
                      onSelected: (_) =>
                          setState(() => _filter = _RouteFilter.favourites),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: routesAsync.when(
              loading: () => ListView(
                padding: const EdgeInsets.all(AppSpacing.pagePadding),
                children: const <Widget>[
                  SkeletonLoader(height: 88),
                  SizedBox(height: AppSpacing.sm),
                  SkeletonLoader(height: 88),
                  SizedBox(height: AppSpacing.sm),
                  SkeletonLoader(height: 88),
                ],
              ),
              error: (_, __) => ErrorState(
                title: l10n.errorGenericTitle,
                message: l10n.errorGenericMessage,
                retryLabel: l10n.actionRetry,
                onRetry: () => ref.invalidate(routesProvider),
              ),
              data: (routes) {
                final String q = _query.trim().toLowerCase();
                final List<BusRoute> filtered = routes.where((route) {
                  if (_filter == _RouteFilter.electric && !route.isElectric) {
                    return false;
                  }
                  if (_filter == _RouteFilter.favourites &&
                      !favourites.contains(route.id)) {
                    return false;
                  }
                  if (q.isEmpty) return true;
                  return route.number.toLowerCase().contains(q) ||
                      route.name.toLowerCase().contains(q) ||
                      route.origin.toLowerCase().contains(q) ||
                      route.destination.toLowerCase().contains(q);
                }).toList(growable: false);

                if (filtered.isEmpty) {
                  return EmptyState(
                    title: l10n.routesEmptyTitle,
                    message: l10n.routesEmptyMessage,
                    actionLabel: l10n.routesFilterAll,
                    onAction: () => setState(() {
                      _filter = _RouteFilter.all;
                      _query = '';
                      _searchController.clear();
                    }),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(routesProvider),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.pagePadding),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final BusRoute route = filtered[index];
                      final bool isFav = favourites.contains(route.id);

                      return AppCard(
                        onTap: () => context.pushNamed(
                          AppRoutes.routeDetailsName,
                          pathParameters: <String, String>{'routeId': route.id},
                        ),
                        child: Row(
                          children: <Widget>[
                            RouteNumberBadge(routeNumber: route.number),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    route.name,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Wrap(
                                    spacing: AppSpacing.sm,
                                    runSpacing: AppSpacing.xs,
                                    children: <Widget>[
                                      Text(
                                        l10n.routeFrequency(
                                          route.frequencyMinutes,
                                        ),
                                        style: AppTypography.tabularNumeric(
                                          theme.textTheme.bodySmall,
                                        ),
                                      ),
                                      Text(
                                        l10n.routeFare(route.fareInr),
                                        style: AppTypography.tabularNumeric(
                                          theme.textTheme.bodySmall,
                                        ),
                                      ),
                                      if (route.isElectric)
                                        StatusChip(
                                          label: l10n.routeElectricBadge,
                                          status: TransitStatus.success,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: l10n.routesFilterFavourites,
                              icon: Icon(
                                isFav
                                    ? LucideIcons.heart
                                    : LucideIcons.heart,
                                color: isFav
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                              onPressed: () => ref
                                  .read(favoriteRoutesProvider.notifier)
                                  .toggle(route.id),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

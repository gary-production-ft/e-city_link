import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/design_system/app_spacing.dart';
import '../../../core/domain/models/models.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/providers/transit_providers.dart';
import '../../../shared/widgets/widgets.dart';

class ServiceAlertsScreen extends ConsumerWidget {
  const ServiceAlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<List<ServiceAlert>> alertsAsync = ref.watch(alertsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.homeServiceAlerts)),
      body: alertsAsync.when(
        loading: () => ListView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: const <Widget>[
            SkeletonLoader(height: 96),
            SizedBox(height: AppSpacing.sm),
            SkeletonLoader(height: 96),
          ],
        ),
        error: (_, __) => ErrorState(
          title: l10n.errorGenericTitle,
          message: l10n.errorGenericMessage,
          retryLabel: l10n.actionRetry,
          onRetry: () => ref.invalidate(alertsProvider),
        ),
        data: (alerts) {
          if (alerts.isEmpty) {
            return EmptyState(
              title: l10n.homeServiceAlerts,
              message: l10n.routesEmptyMessage,
              icon: LucideIcons.checkCircle2,
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(alertsProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              itemCount: alerts.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final ServiceAlert alert = alerts[index];
                return AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          StatusChip(
                            label: _severityLabel(l10n, alert.severity),
                            status: alert.severity,
                          ),
                          const Spacer(),
                          Text(
                            alert.updatedLabel,
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(alert.title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Text(alert.description, style: theme.textTheme.bodyMedium),
                      if (alert.affectedRouteIds.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.xs,
                          children: alert.affectedRouteIds
                              .map(
                                (id) => RouteNumberBadge(
                                  routeNumber: id,
                                  compact: true,
                                ),
                              )
                              .toList(growable: false),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  String _severityLabel(AppLocalizations l10n, TransitStatus status) {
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

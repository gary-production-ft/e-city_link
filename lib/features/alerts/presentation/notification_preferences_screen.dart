import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/design_system/app_spacing.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/providers/settings_providers.dart';
import '../../../shared/widgets/widgets.dart';

class NotificationPreferencesScreen extends ConsumerWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final NotificationSettings settings = ref.watch(notificationSettingsProvider);
    final NotificationSettingsNotifier notifier =
        ref.read(notificationSettingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.notifTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: <Widget>[
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                SwitchListTile(
                  title: Text(l10n.notifArrivals),
                  subtitle: Text(l10n.notifArrivalsDesc),
                  value: settings.arrivalReminders,
                  onChanged: notifier.setArrivalReminders,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(l10n.notifDisruptions),
                  subtitle: Text(l10n.notifDisruptionsDesc),
                  value: settings.serviceDisruptions,
                  onChanged: notifier.setServiceDisruptions,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(l10n.notifElectric),
                  subtitle: Text(l10n.notifElectricDesc),
                  value: settings.electricFleetUpdates,
                  onChanged: notifier.setElectricFleetUpdates,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          InfoCard(
            icon: LucideIcons.bell,
            title: l10n.notifTitle,
            message: l10n.notifPushNote,
          ),
        ],
      ),
    );
  }
}

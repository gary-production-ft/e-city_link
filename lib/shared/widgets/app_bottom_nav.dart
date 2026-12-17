import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/l10n/l10n_extensions.dart';

/// Bottom navigation bar for Nashik Transit's primary passenger sections.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    required this.currentIndex,
    required this.onDestinationSelected,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onDestinationSelected,
      destinations: <NavigationDestination>[
        NavigationDestination(
          icon: const Icon(LucideIcons.home),
          label: l10n.navHome,
          tooltip: l10n.navHome,
        ),
        NavigationDestination(
          icon: const Icon(LucideIcons.navigation),
          label: l10n.navPlan,
          tooltip: l10n.navPlan,
        ),
        NavigationDestination(
          icon: const Icon(LucideIcons.map),
          label: l10n.navLiveMap,
          tooltip: l10n.navLiveMap,
        ),
        NavigationDestination(
          icon: const Icon(LucideIcons.ticket),
          label: l10n.navTickets,
          tooltip: l10n.navTickets,
        ),
        NavigationDestination(
          icon: const Icon(LucideIcons.settings),
          label: l10n.navSettings,
          tooltip: l10n.navSettings,
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/design_system/app_spacing.dart';
import 'app_cards.dart';
import 'state_widgets.dart';

/// Clean placeholder scaffold for unbuilt feature screens.
class FeaturePlaceholderScaffold extends StatelessWidget {
  const FeaturePlaceholderScaffold({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.actions = const <Widget>[],
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: <Widget>[
          InfoCard(
            icon: icon,
            title: title,
            message: subtitle,
          ),
          if (actions.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            ...actions,
          ],
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Preview Placeholder'),
          const SizedBox(height: AppSpacing.sm),
          const AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SkeletonLoader(height: 20, width: 180),
                SizedBox(height: AppSpacing.sm),
                SkeletonLoader(height: 14),
                SizedBox(height: AppSpacing.xs),
                SkeletonLoader(height: 14, width: 220),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../core/design_system/app_spacing.dart';
import '../../../../shared/widgets/widgets.dart';
import '../providers/assistant_providers.dart';

class AssistantPrivacyDataScreen extends ConsumerWidget {
  const AssistantPrivacyDataScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AssistantState state = ref.watch(assistantControllerProvider);
    final AssistantController controller =
        ref.read(assistantControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy and data')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: <Widget>[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(LucideIcons.shieldCheck, color: theme.colorScheme.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Your voice and privacy',
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'City Link AI does not store raw audio by default. '
                  'No background recording is ever used. '
                  'Built with recognised security standards (OWASP MASVS/ASVS, OWASP LLM Top 10, DPDP Act) — alignment, not certification.',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SwitchListTile(
            title: const Text('Save masked transcripts (opt-in)'),
            subtitle: const Text('Off by default. Personal details are masked.'),
            value: state.saveTranscriptsOptIn,
            onChanged: controller.setSaveTranscriptsOptIn,
          ),
          const SizedBox(height: AppSpacing.md),
          SecondaryButton(
            label: 'Delete conversation history',
            onPressed: () {
              controller.clearHistory();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Conversation deleted.')),
              );
            },
          ),
        ],
      ),
    );
  }
}

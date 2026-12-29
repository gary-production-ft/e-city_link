import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_radius.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../shared/widgets/widgets.dart';
import '../domain/assistant_models.dart';
import '../providers/assistant_providers.dart';
import 'privacy_data_screen.dart';
import 'widgets/liquid_glass_mic_orb.dart';

Future<void> showCityLinkAiSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const AssistantSheet(),
  );
}

class AssistantSheet extends ConsumerStatefulWidget {
  const AssistantSheet({super.key});

  @override
  ConsumerState<AssistantSheet> createState() => _AssistantSheetState();
}

class _AssistantSheetState extends ConsumerState<AssistantSheet> {
  final TextEditingController _inputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _sendTyped() {
    final String text = _inputController.text.trim();
    if (text.isEmpty) return;
    _inputController.clear();
    ref.read(assistantControllerProvider.notifier).sendMessage(text);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AssistantState state = ref.watch(assistantControllerProvider);
    final AssistantController controller =
        ref.read(assistantControllerProvider.notifier);
    final bool isDark = theme.brightness == Brightness.dark;

    // SOLID high-contrast background for chat readability (never text on glass).
    final Color sheetBg =
        isDark ? AppColors.darkBackground : AppColors.riverstoneCream;

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.55,
      maxChildSize: 0.96,
      builder: (context, scrollController) {
        return DecoratedBox(
          decoration: BoxDecoration(
            color: sheetBg,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.cardLg),
            ),
            border: Border.all(
              color: theme.colorScheme.outlineVariant,
            ),
          ),
          child: Column(
            children: <Widget>[
              // Handle + Header
              const SizedBox(height: AppSpacing.sm),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outline,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePadding,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(LucideIcons.sparkles, color: AppColors.godavariTeal),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'City Link AI',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    // Language override chip
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: state.languageOverride,
                        items: const <DropdownMenuItem<String>>[
                          DropdownMenuItem(value: 'auto', child: Text('Auto')),
                          DropdownMenuItem(value: 'en', child: Text('EN')),
                          DropdownMenuItem(value: 'mr', child: Text('मराठी')),
                          DropdownMenuItem(value: 'hi', child: Text('हिन्दी')),
                        ],
                        onChanged: (v) {
                          if (v != null) controller.setLanguageOverride(v);
                        },
                      ),
                    ),
                    IconButton(
                      icon: const Icon(LucideIcons.shield),
                      tooltip: 'Privacy and data',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const AssistantPrivacyDataScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Always-visible "Talk to a person" helpline bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePadding,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(LucideIcons.phoneCall, size: 18),
                        label: Text(
                          () {
                            final AppLocalizations? l10n =
                                Localizations.of<AppLocalizations>(
                              context,
                              AppLocalizations,
                            );
                            final String base =
                                l10n?.assistantTalkToPerson112 ??
                                    'Talk to a person (112)';
                            return AppConfig.hasHelplineNumber
                                ? '$base / ${AppConfig.helplineNumber}'
                                : base;
                          }(),
                        ),
                        onPressed: () {
                          final AppLocalizations? l10n =
                              Localizations.of<AppLocalizations>(
                            context,
                            AppLocalizations,
                          );
                          final String base = l10n?.assistantEmergency112 ??
                              'Emergency: 112';
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                AppConfig.hasHelplineNumber
                                    ? '$base • ${AppConfig.helplineNumber}'
                                    : base,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.sm),

              // Friendly mic permission-denied banner
              if (state.micPermission == MicPermissionStatus.denied)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pagePadding,
                    vertical: AppSpacing.xs,
                  ),
                  child: AppCard(
                    child: Row(
                      children: <Widget>[
                        const Icon(LucideIcons.micOff, color: AppColors.alert),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Microphone is off. You can type your question below anytime.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Conversation list
              Expanded(
                child: state.messages.isEmpty
                    ? _SuggestedPrompts(onPick: controller.sendMessage)
                    : ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.all(AppSpacing.pagePadding),
                        itemCount: state.messages.length,
                        itemBuilder: (context, index) {
                          final AssistantMessage msg = state.messages[index];
                          return _MessageBubble(
                            message: msg,
                            speechRate: state.speechRate,
                            onReplay: () => controller.replayMessage(msg),
                            onStop: controller.stopSpeaking,
                            onSpeedChange: controller.setSpeechRate,
                            onConfirm: (accepted) {
                              controller.resolveConfirmation(msg.id, accepted);
                              if (accepted &&
                                  msg.confirmation?.action ==
                                      'prepare_ticket_purchase') {
                                Navigator.of(context).pop();
                                context.goNamed(AppRoutes.ticketsName);
                              }
                            },
                          );
                        },
                      ),
              ),

              // Low-confidence "Did you say ...?" prompt
              if (state.lowConfidencePrompt != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pagePadding,
                    vertical: AppSpacing.xs,
                  ),
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Did you say "${state.lowConfidencePrompt}"?',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: PrimaryButton(
                                label: 'Yes',
                                onPressed: () =>
                                    controller.confirmLowConfidenceTranscript(true),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: SecondaryButton(
                                label: 'No',
                                onPressed: () =>
                                    controller.confirmLowConfidenceTranscript(false),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

              // Live transcript indicator while listening
              if (state.orbState == AssistantOrbState.listening &&
                  state.liveTranscript.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pagePadding,
                    vertical: AppSpacing.xs,
                  ),
                  child: Text(
                    state.liveTranscript,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),

              // Input bar + Push-to-talk Orb
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.pagePadding),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          controller: _inputController,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendTyped(),
                          decoration: InputDecoration(
                            hintText: 'Ask in English, मराठी or हिन्दी…',
                            filled: true,
                            fillColor: isDark
                                ? AppColors.darkSurface
                                : AppColors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AppRadius.card),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      IconButton.filled(
                        icon: const Icon(LucideIcons.send),
                        tooltip: 'Send message',
                        onPressed: _sendTyped,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      LiquidGlassMicOrb(
                        state: state.orbState,
                        soundLevel: state.soundLevel,
                        size: 52,
                        onTap: controller.requestMicAndListen,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SuggestedPrompts extends StatelessWidget {
  const _SuggestedPrompts({required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<({IconData icon, String label, String prompt})> items =
        <({IconData icon, String label, String prompt})>[
      (icon: LucideIcons.bus, label: 'Next bus', prompt: 'Next bus from CBS'),
      (
        icon: LucideIcons.navigation,
        label: 'Reach a place',
        prompt: 'How do I reach College Road from CBS?'
      ),
      (
        icon: LucideIcons.ticket,
        label: 'Buy a ticket',
        prompt: 'Buy 1 ticket for 401E'
      ),
      (icon: LucideIcons.helpCircle, label: 'Help', prompt: 'How do I use this app?'),
    ];

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      children: <Widget>[
        Text(
          'How can I help you today?',
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.md),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: AppSpacing.sm,
          mainAxisSpacing: AppSpacing.sm,
          childAspectRatio: 1.5,
          children: items
              .map(
                (item) => AppCard(
                  onTap: () => onPick(item.prompt),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(item.icon, color: theme.colorScheme.primary, size: 28),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        item.label,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.speechRate,
    required this.onReplay,
    required this.onStop,
    required this.onSpeedChange,
    required this.onConfirm,
  });

  final AssistantMessage message;
  final double speechRate;
  final VoidCallback onReplay;
  final VoidCallback onStop;
  final ValueChanged<double> onSpeedChange;
  final ValueChanged<bool> onConfirm;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isUser = message.sender == AssistantSender.user;
    final bool isDark = theme.brightness == Brightness.dark;

    // Solid high-contrast surfaces only (WCAG AA readable).
    final Color bubbleColor = message.isEmergency
        ? (isDark ? const Color(0xFF4A1D1B) : const Color(0xFFFCE8E6))
        : isUser
            ? AppColors.godavariTeal
            : (isDark ? AppColors.darkSurface : AppColors.white);

    final Color textColor = message.isEmergency
        ? (isDark ? AppColors.white : AppColors.alertTextLight)
        : isUser
            ? AppColors.white
            : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        padding: const EdgeInsets.all(AppSpacing.md),
        constraints: const BoxConstraints(maxWidth: 340),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(
            color: message.isEmergency
                ? AppColors.alert
                : theme.colorScheme.outlineVariant,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Plain text only — never render HTML/markdown from model output.
            Text(
              message.text.isEmpty && message.isStreaming
                  ? 'Thinking…'
                  : message.text,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: textColor,
                height: 1.45,
              ),
            ),
            if (!isUser && message.text.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: 4,
                children: <Widget>[
                  IconButton(
                    icon: const Icon(LucideIcons.volume2, size: 18),
                    tooltip: 'Replay answer',
                    onPressed: onReplay,
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.square, size: 16),
                    tooltip: 'Stop speaking',
                    onPressed: onStop,
                  ),
                  TextButton(
                    onPressed: () =>
                        onSpeedChange(speechRate >= 1.25 ? 0.85 : speechRate + 0.2),
                    child: Text('${speechRate.toStringAsFixed(1)}x'),
                  ),
                ],
              ),
            ],
            if (message.confirmation != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceElevated
                      : AppColors.lightSurfaceVariant,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      message.confirmation!.summary,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (message.confirmation!.resolved)
                      Text(
                        message.confirmation!.accepted == true
                            ? 'Confirmed by you.'
                            : 'Cancelled.',
                        style: theme.textTheme.bodySmall,
                      )
                    else
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: PrimaryButton(
                              label: 'Yes',
                              onPressed: () => onConfirm(true),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: SecondaryButton(
                              label: 'No',
                              onPressed: () => onConfirm(false),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

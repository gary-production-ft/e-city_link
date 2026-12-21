import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_motion.dart';
import '../../domain/assistant_models.dart';

/// Floating liquid-glass mic orb for City Link AI.
/// Respects reduced motion via [MediaQuery.disableAnimationsOf].
class LiquidGlassMicOrb extends StatelessWidget {
  const LiquidGlassMicOrb({
    required this.state,
    required this.onTap,
    super.key,
    this.soundLevel = 0.0,
    this.size = 64,
  });

  final AssistantOrbState state;
  final VoidCallback onTap;
  final double soundLevel;
  final double size;

  IconData _iconForState() {
    switch (state) {
      case AssistantOrbState.listening:
        return LucideIcons.mic;
      case AssistantOrbState.thinking:
        return LucideIcons.sparkles;
      case AssistantOrbState.speaking:
        return LucideIcons.volume2;
      case AssistantOrbState.idle:
        return LucideIcons.mic;
    }
  }

  String _semanticLabel() {
    switch (state) {
      case AssistantOrbState.listening:
        return 'City Link AI listening';
      case AssistantOrbState.thinking:
        return 'City Link AI thinking';
      case AssistantOrbState.speaking:
        return 'City Link AI speaking';
      case AssistantOrbState.idle:
        return 'Open City Link AI assistant';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final double scale = reduceMotion
        ? 1.0
        : state == AssistantOrbState.listening
            ? 1.0 + (soundLevel.clamp(0.0, 1.0) * 0.14)
            : state == AssistantOrbState.thinking
                ? 1.06
                : 1.0;

    return Semantics(
      button: true,
      label: _semanticLabel(),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: AnimatedScale(
          scale: scale,
          duration: reduceMotion ? Duration.zero : AppMotion.fast,
          curve: AppMotion.standard,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppColors.godavariTeal.withValues(
                    alpha: state == AssistantOrbState.listening ? 0.52 : 0.35,
                  ),
                  blurRadius: state == AssistantOrbState.listening ? 22 : 16,
                  spreadRadius: state == AssistantOrbState.listening ? 4 : 1,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipOval(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[
                        AppColors.darkPrimary.withValues(alpha: 0.92),
                        AppColors.godavariTeal.withValues(alpha: 0.95),
                      ],
                    ),
                    border: Border.all(
                      color: AppColors.white.withValues(alpha: 0.48),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    _iconForState(),
                    color: AppColors.white,
                    size: size * 0.42,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

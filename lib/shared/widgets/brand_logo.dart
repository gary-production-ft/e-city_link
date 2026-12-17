import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/design_system/app_colors.dart';
import '../../core/design_system/app_spacing.dart';

/// Temporary vector brand mark for Nashik Transit ("Godavari Modern").
///
/// Combines three geometric motifs designed to scale down cleanly to app-icon
/// sizes (24dp-48dp):
/// 1. Sahyadri mountain ridge
/// 2. Flowing Godavari river curve
/// 3. Forward-moving transit arrow/form
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    this.size = 48,
    this.showWordmark = false,
    this.semanticLabel = '${AppConstants.appName} logo',
    super.key,
  });

  final double size;
  final bool showWordmark;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    final Widget mark = Semantics(
      image: true,
      label: semanticLabel,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _BrandLogoPainter(
            containerColor:
                isDark ? AppColors.forestCanopy : AppColors.godavariTeal,
            mountainColor:
                isDark ? AppColors.sahyadriMist : AppColors.sahyadriMist,
            riverColor: AppColors.white,
            accentColor: AppColors.vineyardOchre,
          ),
        ),
      ),
    );

    if (!showWordmark) {
      return mark;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        mark,
        const SizedBox(width: AppSpacing.sm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              AppConstants.appName,
              style: theme.textTheme.titleLarge,
            ),
            Text(
              AppConstants.brandTagline,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ],
    );
  }
}

class _BrandLogoPainter extends CustomPainter {
  const _BrandLogoPainter({
    required this.containerColor,
    required this.mountainColor,
    required this.riverColor,
    required this.accentColor,
  });

  final Color containerColor;
  final Color mountainColor;
  final Color riverColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Rounded-square app icon container
    final RRect bg = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(w * 0.24),
    );
    canvas.drawRRect(bg, Paint()..color = containerColor);

    // 1. Geometric Sahyadri mountain ridge
    final Path mountain = Path()
      ..moveTo(w * 0.16, h * 0.62)
      ..lineTo(w * 0.38, h * 0.28)
      ..lineTo(w * 0.54, h * 0.48)
      ..lineTo(w * 0.68, h * 0.34)
      ..lineTo(w * 0.84, h * 0.62)
      ..close();
    canvas.drawPath(
      mountain,
      Paint()..color = mountainColor.withValues(alpha: 0.38),
    );

    // 2. Flowing Godavari river S-curve
    final Path river = Path()
      ..moveTo(w * 0.16, h * 0.72)
      ..cubicTo(
        w * 0.35,
        h * 0.58,
        w * 0.52,
        h * 0.84,
        w * 0.82,
        h * 0.66,
      );
    canvas.drawPath(
      river,
      Paint()
        ..color = riverColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = (w * 0.085).clamp(1.8, 8.0)
        ..strokeCap = StrokeCap.round,
    );

    // 3. Forward-moving transit form (sleek directional chevron)
    final Path forwardForm = Path()
      ..moveTo(w * 0.54, h * 0.36)
      ..lineTo(w * 0.80, h * 0.50)
      ..lineTo(w * 0.54, h * 0.60)
      ..lineTo(w * 0.62, h * 0.50)
      ..close();
    canvas.drawPath(forwardForm, Paint()..color = accentColor);
  }

  @override
  bool shouldRepaint(covariant _BrandLogoPainter oldDelegate) {
    return oldDelegate.containerColor != containerColor ||
        oldDelegate.mountainColor != mountainColor ||
        oldDelegate.riverColor != riverColor ||
        oldDelegate.accentColor != accentColor;
  }
}

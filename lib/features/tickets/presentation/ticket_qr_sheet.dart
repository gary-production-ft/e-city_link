import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screen_brightness/screen_brightness.dart';

import '../../../core/design_system/app_colors.dart';
import '../../../core/design_system/app_radius.dart';
import '../../../core/design_system/app_spacing.dart';
import '../../../core/domain/models/digital_ticket.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/widgets.dart';

/// High-contrast QR ticket modal with automatic screen-brightness boost.
class TicketQrSheet extends StatefulWidget {
  const TicketQrSheet({
    required this.ticket,
    super.key,
  });

  final DigitalTicket ticket;

  @override
  State<TicketQrSheet> createState() => _TicketQrSheetState();
}

class _TicketQrSheetState extends State<TicketQrSheet> {
  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _remaining = widget.ticket.remainingValidity(DateTime.now());
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _remaining = widget.ticket.remainingValidity(DateTime.now());
      });
    });
    _boostBrightness();
  }

  Future<void> _boostBrightness() async {
    try {
      await ScreenBrightness().setApplicationScreenBrightness(1.0);
    } catch (_) {
      // Safe no-op on unsupported platforms or widget test bindings.
    }
  }

  Future<void> _restoreBrightness() async {
    try {
      await ScreenBrightness().resetApplicationScreenBrightness();
    } catch (_) {
      // Safe no-op on unsupported platforms or widget test bindings.
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _restoreBrightness();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final String h = d.inHours.toString().padLeft(2, '0');
    final String m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final String s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = context.l10n;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  RouteNumberBadge(routeNumber: widget.ticket.routeNumber),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          widget.ticket.routeName,
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          '${widget.ticket.id} • ${l10n.ticketsPassengers(widget.ticket.passengerCount)}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  StatusChip(
                    label: l10n.ticketsStatusActive,
                    status: TransitStatus.success,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // High-contrast QR on pure white card with generous quiet zone
              Semantics(
                label: 'QR Ticket ${widget.ticket.id}',
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: AppRadius.cardLgBorder,
                    border: Border.all(color: AppColors.lightBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: QrImageView(
                      data: widget.ticket.qrPayload,
                      size: 210,
                      backgroundColor: AppColors.white,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: AppColors.deccanCharcoal,
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: AppColors.deccanCharcoal,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              Text(
                l10n.ticketsValidFor(_formatDuration(_remaining)),
                style: AppTypography.tabularNumeric(
                  theme.textTheme.headlineMedium,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    LucideIcons.sun,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      l10n.ticketsQrHint,
                      style: theme.textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              SecondaryButton(
                label: l10n.actionCancel,
                expand: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

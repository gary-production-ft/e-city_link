import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/design_system/app_spacing.dart';
import '../../../core/domain/models/digital_ticket.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/providers/ticket_providers.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/widgets.dart';
import 'purchase_ticket_screen.dart';
import 'ticket_qr_sheet.dart';

class TicketsScreen extends ConsumerStatefulWidget {
  const TicketsScreen({super.key});

  @override
  ConsumerState<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends ConsumerState<TicketsScreen> {
  bool _showActive = true;
  Timer? _countdownTicker;

  @override
  void initState() {
    super.initState();
    _countdownTicker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _countdownTicker?.cancel();
    super.dispose();
  }

  void _openQr(DigitalTicket ticket) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => TicketQrSheet(ticket: ticket),
    );
  }

  Future<void> _openPurchase() async {
    final DigitalTicket? newTicket = await Navigator.of(context).push<DigitalTicket>(
      MaterialPageRoute<DigitalTicket>(
        builder: (_) => const PurchaseTicketScreen(),
      ),
    );
    if (newTicket != null && mounted) {
      setState(() => _showActive = true);
      _openQr(newTicket);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = context.l10n;
    final List<DigitalTicket> allTickets = ref.watch(ticketsProvider);
    final DateTime now = DateTime.now();

    final List<DigitalTicket> filtered = allTickets.where((t) {
      final TicketStatus s = t.effectiveStatus(now);
      return _showActive
          ? s == TicketStatus.active
          : s != TicketStatus.active;
    }).toList(growable: false);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.ticketsMyTickets)),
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                PrimaryButton(
                  label: l10n.ticketsBuyNew,
                  icon: LucideIcons.plus,
                  expand: true,
                  onPressed: _openPurchase,
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: <Widget>[
                    ChoiceChip(
                      label: Text(l10n.ticketsActiveTab),
                      selected: _showActive,
                      onSelected: (_) => setState(() => _showActive = true),
                    ),
                    ChoiceChip(
                      label: Text(l10n.ticketsHistoryTab),
                      selected: !_showActive,
                      onSelected: (_) => setState(() => _showActive = false),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? EmptyState(
                    title: l10n.ticketsEmptyActive,
                    message: l10n.ticketsEmptyActiveMessage,
                    icon: LucideIcons.ticket,
                    actionLabel: l10n.ticketsBuyNew,
                    onAction: _openPurchase,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.pagePadding),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final DigitalTicket ticket = filtered[index];
                      final TicketStatus effective = ticket.effectiveStatus(now);
                      final Duration rem = ticket.remainingValidity(now);
                      final String remLabel =
                          '${rem.inHours}h ${rem.inMinutes % 60}m';

                      return AppCard(
                        onTap: effective == TicketStatus.active
                            ? () => _openQr(ticket)
                            : null,
                        child: Row(
                          children: <Widget>[
                            RouteNumberBadge(routeNumber: ticket.routeNumber),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    ticket.routeName,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    '${l10n.ticketsPassengers(ticket.passengerCount)} • ₹${ticket.totalFareInr}',
                                    style: AppTypography.tabularNumeric(
                                      theme.textTheme.bodySmall,
                                    ),
                                  ),
                                  if (effective == TicketStatus.active) ...<Widget>[
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      l10n.ticketsValidFor(remLabel),
                                      style: AppTypography.tabularNumeric(
                                        theme.textTheme.labelMedium,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: <Widget>[
                                StatusChip(
                                  label: _statusLabel(l10n, effective),
                                  status: _statusVariant(effective),
                                ),
                                if (effective == TicketStatus.active) ...<Widget>[
                                  const SizedBox(height: AppSpacing.xs),
                                  Icon(
                                    LucideIcons.qrCode,
                                    size: 20,
                                    color: theme.colorScheme.primary,
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(AppLocalizations l10n, TicketStatus status) {
    switch (status) {
      case TicketStatus.active:
        return l10n.ticketsStatusActive;
      case TicketStatus.used:
        return l10n.ticketsStatusUsed;
      case TicketStatus.expired:
        return l10n.ticketsStatusExpired;
    }
  }

  TransitStatus _statusVariant(TicketStatus status) {
    switch (status) {
      case TicketStatus.active:
        return TransitStatus.success;
      case TicketStatus.used:
        return TransitStatus.warning;
      case TicketStatus.expired:
        return TransitStatus.alert;
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/design_system/app_spacing.dart';
import '../../../core/domain/models/models.dart';
import '../../../core/domain/repositories/payment_repository.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/providers/ticket_providers.dart';
import '../../../core/providers/transit_providers.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/widgets.dart';

/// Mock ticket purchase flow backed by [PaymentRepository] ([MockPaymentRepository]).
class PurchaseTicketScreen extends ConsumerStatefulWidget {
  const PurchaseTicketScreen({super.key});

  @override
  ConsumerState<PurchaseTicketScreen> createState() =>
      _PurchaseTicketScreenState();
}

class _PurchaseTicketScreenState extends ConsumerState<PurchaseTicketScreen> {
  String? _selectedRouteId;
  int _passengerCount = 1;
  PaymentMethod _method = PaymentMethod.upi;
  bool _isSubmitting = false;

  Future<void> _submit(BusRoute route) async {
    setState(() => _isSubmitting = true);
    try {
      final PaymentReceipt receipt =
          await ref.read(ticketsProvider.notifier).purchaseTicket(
                routeId: route.id,
                routeNumber: route.number,
                routeName: route.name,
                farePerPassengerInr: route.fareInr,
                passengerCount: _passengerCount,
                method: _method,
              );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${context.l10n.ticketsPurchaseSuccess} (${receipt.ticket.id})',
          ),
        ),
      );
      Navigator.of(context).pop(receipt.ticket);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<List<BusRoute>> routesAsync = ref.watch(routesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.ticketsBuyNew)),
      body: routesAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.pagePadding),
          child: SkeletonLoader(height: 240),
        ),
        error: (_, __) => ErrorState(
          title: l10n.errorGenericTitle,
          message: l10n.errorGenericMessage,
          retryLabel: l10n.actionRetry,
          onRetry: () => ref.invalidate(routesProvider),
        ),
        data: (routes) {
          if (routes.isEmpty) {
            return EmptyState(
              title: l10n.routesEmptyTitle,
              message: l10n.routesEmptyMessage,
            );
          }

          final BusRoute selectedRoute = routes.firstWhere(
            (r) => r.id == _selectedRouteId,
            orElse: () => routes.first,
          );
          final int totalFare = selectedRoute.fareInr * _passengerCount;

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            children: <Widget>[
              SectionHeader(title: l10n.ticketsSelectRoute),
              const SizedBox(height: AppSpacing.sm),
              ...routes.take(5).map((route) {
                final bool selected = route.id == selectedRoute.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppCard(
                    onTap: () => setState(() => _selectedRouteId = route.id),
                    child: Row(
                      children: <Widget>[
                        RouteNumberBadge(routeNumber: route.number),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(route.name, style: theme.textTheme.titleMedium),
                              Text(
                                l10n.routeFare(route.fareInr),
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          selected
                              ? LucideIcons.checkCircle2
                              : LucideIcons.circle,
                          color: selected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: AppSpacing.md),

              SectionHeader(title: l10n.ticketsPassengerCountLabel),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      l10n.ticketsPassengers(_passengerCount),
                      style: theme.textTheme.titleMedium,
                    ),
                    Row(
                      children: <Widget>[
                        IconButton(
                          tooltip: 'Decrease passengers',
                          icon: const Icon(LucideIcons.minusCircle),
                          onPressed: _passengerCount > 1
                              ? () => setState(() => _passengerCount--)
                              : null,
                        ),
                        Text(
                          '$_passengerCount',
                          style: AppTypography.tabularNumeric(
                            theme.textTheme.titleLarge,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Increase passengers',
                          icon: const Icon(LucideIcons.plusCircle),
                          onPressed: _passengerCount < 4
                              ? () => setState(() => _passengerCount++)
                              : null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              SectionHeader(title: l10n.ticketsPaymentMethod),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  ChoiceChip(
                    label: Text(l10n.ticketsPayUpi),
                    selected: _method == PaymentMethod.upi,
                    onSelected: (_) =>
                        setState(() => _method = PaymentMethod.upi),
                  ),
                  ChoiceChip(
                    label: Text(l10n.ticketsPayCard),
                    selected: _method == PaymentMethod.card,
                    onSelected: (_) =>
                        setState(() => _method = PaymentMethod.card),
                  ),
                  ChoiceChip(
                    label: Text(l10n.ticketsPayWallet),
                    selected: _method == PaymentMethod.wallet,
                    onSelected: (_) =>
                        setState(() => _method = PaymentMethod.wallet),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              InfoCard(
                icon: LucideIcons.receipt,
                title: l10n.ticketsFareSummary,
                message:
                    '${selectedRoute.number} • ${l10n.ticketsPassengers(_passengerCount)} • ₹$totalFare',
              ),
              const SizedBox(height: AppSpacing.lg),

              PrimaryButton(
                label: l10n.ticketsConfirmPay(totalFare),
                icon: LucideIcons.ticket,
                isLoading: _isSubmitting,
                expand: true,
                onPressed: () => _submit(selectedRoute),
              ),
            ],
          );
        },
      ),
    );
  }
}

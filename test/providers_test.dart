import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nashik_transit/core/data/repositories/mock_payment_repository.dart';
import 'package:nashik_transit/core/domain/models/digital_ticket.dart';
import 'package:nashik_transit/core/domain/repositories/payment_repository.dart';
import 'package:nashik_transit/core/providers/settings_providers.dart';
import 'package:nashik_transit/core/providers/ticket_providers.dart';
import 'package:nashik_transit/core/theme/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Providers & Payment Repository', () {
    test('ThemeModeNotifier toggles between light and dark', () {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(themeModeProvider), ThemeMode.system);
      container.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);
      expect(container.read(themeModeProvider), ThemeMode.dark);
      container
          .read(themeModeProvider.notifier)
          .toggleLightDark(Brightness.dark);
      expect(container.read(themeModeProvider), ThemeMode.light);
    });

    test('AccessibilityNotifier updates largerText, reducedMotion, highContrast',
        () async {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(accessibilityProvider.notifier).setLargerText(true);
      await container
          .read(accessibilityProvider.notifier)
          .setReducedMotion(true);
      await container
          .read(accessibilityProvider.notifier)
          .setHighContrast(true);

      final AccessibilitySettings state = container.read(accessibilityProvider);
      expect(state.largerText, isTrue);
      expect(state.reducedMotion, isTrue);
      expect(state.highContrast, isTrue);
    });

    test('MockPaymentRepository & TicketsNotifier issue valid active ticket',
        () async {
      final MockPaymentRepository paymentRepo = MockPaymentRepository();
      final PaymentReceipt receipt = await paymentRepo.purchaseTicket(
        routeId: '101',
        routeNumber: '101',
        routeName: 'CBS ↔ Nashik Road Express',
        farePerPassengerInr: 20,
        passengerCount: 2,
        method: PaymentMethod.upi,
      );
      expect(receipt.amountInr, 40);
      expect(receipt.ticket.status, TicketStatus.active);
      expect(receipt.ticket.qrPayload, contains('101'));

      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);
      final int initialCount = container.read(ticketsProvider).length;

      await container.read(ticketsProvider.notifier).purchaseTicket(
            routeId: '204A',
            routeNumber: '204A',
            routeName: 'CBS ↔ Gangapur Road',
            farePerPassengerInr: 15,
            passengerCount: 1,
            method: PaymentMethod.wallet,
          );
      expect(container.read(ticketsProvider).length, initialCount + 1);
      expect(container.read(ticketsProvider).first.routeNumber, '204A');
    });
  });
}

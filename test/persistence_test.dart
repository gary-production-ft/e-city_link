import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nashik_transit/core/domain/repositories/payment_repository.dart';
import 'package:nashik_transit/core/providers/ticket_providers.dart';
import 'package:nashik_transit/core/theme/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('ThemeModeNotifier persists theme mode across containers', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final ProviderContainer c1 = ProviderContainer();
    addTearDown(c1.dispose);
    await c1.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);

    final ProviderContainer c2 = ProviderContainer();
    addTearDown(c2.dispose);
    c2.read(themeModeProvider);
    await Future<void>.delayed(Duration.zero);

    expect(c2.read(themeModeProvider), ThemeMode.dark);
  });

  test('TicketsNotifier persists purchased tickets across containers', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final ProviderContainer c1 = ProviderContainer();
    addTearDown(c1.dispose);
    final int initialCount = c1.read(ticketsProvider).length;
    await c1.read(ticketsProvider.notifier).purchaseTicket(
          routeId: '101',
          routeNumber: '101',
          routeName: 'CBS <-> Nashik Road Express',
          farePerPassengerInr: 20,
          passengerCount: 1,
          method: PaymentMethod.upi,
        );
    expect(c1.read(ticketsProvider).length, initialCount + 1);

    final ProviderContainer c2 = ProviderContainer();
    addTearDown(c2.dispose);
    c2.read(ticketsProvider);
    await Future<void>.delayed(Duration.zero);

    expect(c2.read(ticketsProvider).length, initialCount + 1);
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nashik_transit/app.dart';
import 'package:nashik_transit/core/data/nashik_mock_data.dart';
import 'package:nashik_transit/core/providers/transit_providers.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets(
      'End-to-end flow: Splash -> Language -> Onboarding -> Home -> Ticket QR',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          liveBusesProvider.overrideWith(
            (ref) => Stream.value(NashikMockData.initialBuses),
          ),
        ],
        child: const NashikTransitApp(),
      ),
    );

    // 1. Splash -> Language Selection (after 1400ms timer)
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();
    expect(find.text('Choose your preferred language for Nashik Transit'),
        findsOneWidget);

    // 2. Language Selection -> Onboarding
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Live Bus Tracking'), findsOneWidget);

    // 3. Onboarding -> Home
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Nearby Stops'), findsOneWidget);

    // 4. Home -> Tickets Tab
    await tester.tap(find.text('Tickets'));
    await tester.pumpAndSettle();
    expect(find.text('My Tickets'), findsOneWidget);

    // 5. Open Active Ticket QR View
    await tester.tap(find.text('401E'));
    await tester.pumpAndSettle();
    expect(find.byType(QrImageView), findsOneWidget);
  });
}

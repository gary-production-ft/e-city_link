import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nashik_transit/core/l10n/generated/app_localizations.dart';
import 'package:nashik_transit/core/theme/app_theme.dart';
import 'package:nashik_transit/features/settings/presentation/settings_screen.dart';
import 'package:nashik_transit/features/tickets/presentation/tickets_screen.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrap(Widget child) {
  return ProviderScope(
    child: MaterialApp(
      theme: AppTheme.light(),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: child,
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Tickets & Settings Widget Tests', () {
    testWidgets('TicketsScreen displays active ticket and opens QR sheet',
        (tester) async {
      await tester.pumpWidget(_wrap(const TicketsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('My Tickets'), findsOneWidget);
      expect(find.text('401E'), findsOneWidget);

      await tester.tap(find.text('401E'));
      await tester.pumpAndSettle();

      expect(find.byType(QrImageView), findsOneWidget);
    });

    testWidgets('SettingsScreen renders profile and accessibility toggles',
        (tester) async {
      await tester.pumpWidget(_wrap(const SettingsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Commuter Profile'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Larger Text'), 300);
      expect(find.text('Larger Text'), findsOneWidget);
      expect(find.text('Reduced Motion'), findsOneWidget);
      expect(find.text('High-Contrast Mode'), findsOneWidget);
    });
  });
}

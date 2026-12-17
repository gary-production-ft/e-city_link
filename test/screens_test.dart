import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nashik_transit/core/l10n/generated/app_localizations.dart';
import 'package:nashik_transit/core/l10n/locale_provider.dart';
import 'package:nashik_transit/core/providers/transit_providers.dart';
import 'package:nashik_transit/core/theme/app_theme.dart';
import 'package:nashik_transit/features/home/presentation/home_screen.dart';
import 'package:nashik_transit/features/live_map/presentation/live_map_screen.dart';
import 'package:nashik_transit/shared/widgets/map/transit_map_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _buildTestApp({
  required Widget child,
  Locale locale = AppLocales.en,
  double textScale = 1.0,
}) {
  return ProviderScope(
    overrides: <Override>[
      liveBusesProvider.overrideWith((ref) async* {
        yield await ref.read(liveBusRepositoryProvider).watchAllBuses().first;
      }),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, widget) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: widget!,
        );
      },
      home: child,
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Passenger Screen Widget Tests', () {
    testWidgets(
        'HomeScreen renders sections and handles Marathi + 2.0x text scale without overflow',
        (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          child: const HomeScreen(),
          locale: AppLocales.mr,
          textScale: 2.0,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('जवळचे थांबे'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('येणाऱ्या बसेस'), 300);
      expect(find.text('येणाऱ्या बसेस'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('सेवा सूचना'), 300);
      expect(find.text('सेवा सूचना'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('LiveMapScreen renders map, next stop, and vehicle details',
        (tester) async {
      await tester.pumpWidget(
        _buildTestApp(child: const LiveMapScreen()),
      );
      await tester.pumpAndSettle();

      expect(
        find.byWidgetPredicate((w) => w is TransitMapView),
        findsOneWidget,
      );
      expect(find.text('Next Stop'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Verified Vehicle Details'),
        200,
        scrollable: find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        ),
      );
      expect(find.text('Verified Vehicle Details'), findsOneWidget);
      expect(find.byType(DraggableScrollableSheet), findsOneWidget);
    });
  });
}

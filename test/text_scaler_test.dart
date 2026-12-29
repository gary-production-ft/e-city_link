import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nashik_transit/app.dart';
import 'package:nashik_transit/core/providers/settings_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'Larger text setting does not override a larger system text scale',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'a11y_larger_text': true,
      });

      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(accessibilityProvider.notifier).setLargerText(true);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
            child: const NashikTransitApp(),
          ),
        ),
      );
      await tester.pump();

      final BuildContext scaffoldContext = tester.element(find.byType(Scaffold).first);
      expect(MediaQuery.textScalerOf(scaffoldContext).scale(1.0), 1.5);
    },
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nashik_transit/core/design_system/app_spacing.dart';
import 'package:nashik_transit/core/theme/app_theme.dart';
import 'package:nashik_transit/shared/widgets/app_buttons.dart';
import 'package:nashik_transit/shared/widgets/app_text_field.dart';
import 'package:nashik_transit/shared/widgets/route_number_badge.dart';

Widget _wrapWithTheme(Widget child) {
  return MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  group('Core Design System Widgets', () {
    testWidgets('PrimaryButton handles tap, loading, disabled, and >=48px target',
        (tester) async {
      int taps = 0;

      await tester.pumpWidget(
        _wrapWithTheme(
          PrimaryButton(
            label: 'Continue',
            onPressed: () => taps++,
          ),
        ),
      );

      final Size buttonSize = tester.getSize(find.byType(PrimaryButton));
      expect(buttonSize.height, greaterThanOrEqualTo(AppSpacing.touchTargetMin));

      await tester.tap(find.text('Continue'));
      expect(taps, 1);

      // Loading state disables tap and renders progress indicator
      await tester.pumpWidget(
        _wrapWithTheme(
          PrimaryButton(
            label: 'Continue',
            isLoading: true,
            onPressed: () => taps++,
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(PrimaryButton));
      expect(taps, 1);
    });

    testWidgets('RouteNumberBadge displays route number with Semantics',
        (tester) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          const RouteNumberBadge(routeNumber: '101'),
        ),
      );

      expect(find.text('101'), findsOneWidget);
      expect(find.bySemanticsLabel('Route 101'), findsOneWidget);
    });

    testWidgets('AppTextField displays label, errorText, and accepts input',
        (tester) async {
      String latestValue = '';

      await tester.pumpWidget(
        _wrapWithTheme(
          AppTextField(
            label: 'Origin Stop',
            hintText: 'Enter stop name',
            errorText: 'Required field',
            onChanged: (value) => latestValue = value,
          ),
        ),
      );

      expect(find.text('Origin Stop'), findsOneWidget);
      expect(find.text('Required field'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'CBS Nashik');
      expect(latestValue, 'CBS Nashik');
    });
  });
}

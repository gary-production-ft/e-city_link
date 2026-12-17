import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nashik_transit/app.dart';
import 'package:nashik_transit/core/l10n/locale_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('Switching locale updates app strings across en, mr, hi',
      (tester) async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const NashikTransitApp(),
      ),
    );
    // Advance past the 1400ms splash timer
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    expect(find.text('Nashik Transit'), findsWidgets);
    expect(find.text('Move Smart. Move Green.'), findsWidgets);

    // Switch to Marathi
    await container.read(localeProvider.notifier).setLocale(AppLocales.mr);
    await tester.pumpAndSettle();
    expect(find.text('नाशिक ट्रान्झिट'), findsWidgets);
    expect(find.text('स्मार्ट प्रवास. हरित प्रवास.'), findsWidgets);

    // Switch to Hindi
    await container.read(localeProvider.notifier).setLocale(AppLocales.hi);
    await tester.pumpAndSettle();
    expect(find.text('नासिक ट्रांज़िट'), findsWidgets);
    expect(find.text('स्मार्ट चलें. हरित चलें.'), findsWidgets);
  });
}

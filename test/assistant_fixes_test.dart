import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nashik_transit/core/l10n/generated/app_localizations.dart';
import 'package:nashik_transit/core/routing/app_routes.dart';
import 'package:nashik_transit/features/assistant/data/mock_assistant_repository.dart';
import 'package:nashik_transit/features/assistant/presentation/assistant_sheet.dart';

void main() {
  test('MockAssistantRepository returns different ETAs for different stops',
      () async {
    final MockAssistantRepository repo = MockAssistantRepository();

    final cbsChunks = await repo
        .sendMessage(
          message: 'Next bus from CBS',
          languageCode: 'en',
          isOffline: false,
        )
        .toList();
    final collegeChunks = await repo
        .sendMessage(
          message: 'Next bus from College Road',
          languageCode: 'en',
          isOffline: false,
        )
        .toList();

    final String cbsReply = cbsChunks.map((c) => c.delta).join();
    final String collegeReply = collegeChunks.map((c) => c.delta).join();

    expect(cbsReply, contains('4 minutes'));
    expect(collegeReply, contains('6 minutes'));
    expect(cbsReply, isNot(equals(collegeReply)));
  });

  testWidgets('Assistant Yes button navigates to ticket screen',
      (WidgetTester tester) async {
    final GoRouter router = GoRouter(
      initialLocation: '/',
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (BuildContext context, _) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showCityLinkAiSheet(context),
                child: const Text('OPEN_AI'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.ticketsPath,
          name: AppRoutes.ticketsName,
          builder: (_, __) => const Scaffold(body: Text('TICKETS_SCREEN')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );

    await tester.tap(find.text('OPEN_AI'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Buy a ticket');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    expect(find.text('Yes'), findsOneWidget);
    await tester.ensureVisible(find.text('Yes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();

    expect(find.text('TICKETS_SCREEN'), findsOneWidget);
  });
}

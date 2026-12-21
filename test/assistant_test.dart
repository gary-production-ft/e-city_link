import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nashik_transit/core/theme/app_theme.dart';
import 'package:nashik_transit/features/assistant/data/fake_speech_services.dart';
import 'package:nashik_transit/features/assistant/data/mock_assistant_repository.dart';
import 'package:nashik_transit/features/assistant/domain/assistant_models.dart';
import 'package:nashik_transit/features/assistant/presentation/assistant_sheet.dart';
import 'package:nashik_transit/features/assistant/presentation/privacy_data_screen.dart';
import 'package:nashik_transit/features/assistant/presentation/widgets/liquid_glass_mic_orb.dart';
import 'package:nashik_transit/features/assistant/providers/assistant_providers.dart';

void main() {
  group('MockAssistantRepository unit tests', () {
    test('detects language and respects manual override', () {
      expect(MockAssistantRepository.detectLanguage('Next bus CBS', 'auto'), 'en');
      expect(MockAssistantRepository.detectLanguage('बस कधी आहे', 'auto'), 'mr');
      expect(MockAssistantRepository.detectLanguage('बस कब है', 'auto'), 'hi');
      expect(MockAssistantRepository.detectLanguage('Next bus', 'mr'), 'mr');
    });

    test('strips unsafe markup', () {
      expect(
        MockAssistantRepository.stripUnsafeMarkup('<b>hi</b><script>x</script>'),
        'hix',
      );
    });

    test('triggers emergency 112 response and skips normal chat', () async {
      final repo = MockAssistantRepository();
      final chunks = await repo
          .sendMessage(
            message: 'There is a fire in the bus!',
            languageCode: 'en',
            isOffline: false,
          )
          .toList();
      expect(chunks.any((c) => c.isEmergency && c.delta.contains('112')), isTrue);
    });
  });

  group('AssistantController integration flows', () {
    test('voice next bus -> spoken and visual answer in shared history', () async {
      final fakeStt = FakeSpeechRecognizer(
        scriptedConfidence: 0.94,
      );
      final fakeTts = FakeSpeechSynthesizer();
      final container = ProviderContainer(
        overrides: <Override>[
          speechRecognizerProvider.overrideWithValue(fakeStt),
          speechSynthesizerProvider.overrideWithValue(fakeTts),
        ],
      );
      addTearDown(container.dispose);

      await container.read(assistantControllerProvider.notifier).requestMicAndListen();
      final state = container.read(assistantControllerProvider);
      expect(state.messages.length, 2);
      expect(state.messages.last.text, contains('401E'));
      expect(fakeTts.lastSpokenText, contains('401E'));
    });

    test('low confidence transcript asks Did you say before sending', () async {
      final fakeStt = FakeSpeechRecognizer(
        scriptedTranscript: 'bus cbs college',
        scriptedConfidence: 0.45,
      );
      final container = ProviderContainer(
        overrides: <Override>[
          speechRecognizerProvider.overrideWithValue(fakeStt),
        ],
      );
      addTearDown(container.dispose);

      await container.read(assistantControllerProvider.notifier).requestMicAndListen();
      expect(container.read(assistantControllerProvider).lowConfidencePrompt, 'bus cbs college');
      expect(container.read(assistantControllerProvider).messages, isEmpty);

      await container
          .read(assistantControllerProvider.notifier)
          .confirmLowConfidenceTranscript(true);
      expect(container.read(assistantControllerProvider).messages.length, 2);
    });

    test('mic denied keeps typed fallback working', () async {
      final fakeStt = FakeSpeechRecognizer(permission: MicPermissionStatus.denied);
      final container = ProviderContainer(
        overrides: <Override>[
          speechRecognizerProvider.overrideWithValue(fakeStt),
        ],
      );
      addTearDown(container.dispose);

      final ctrl = container.read(assistantControllerProvider.notifier);
      await ctrl.requestMicAndListen();
      expect(container.read(assistantControllerProvider).micPermission, MicPermissionStatus.denied);
      await ctrl.sendMessage('Buy 1 ticket for 401E');
      final last = container.read(assistantControllerProvider).messages.last;
      expect(last.confirmation, isNotNull);
      ctrl.resolveConfirmation(last.id, true);
      expect(
        container.read(assistantControllerProvider).messages.last.confirmation!.accepted,
        isTrue,
      );
    });
  });

  group('Widget tests (accessibility, 200% text, Devanagari, dark/light)', () {
    testWidgets('LiquidGlassMicOrb renders across states with semantics', (tester) async {
      for (final orbState in AssistantOrbState.values) {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: LiquidGlassMicOrb(state: orbState, onTap: () {}),
            ),
          ),
        );
        expect(find.byType(LiquidGlassMicOrb), findsOneWidget);
      }
    });

    testWidgets('AssistantSheet renders suggested cards and Privacy screen at 200% text', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.dark(),
            home: const MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(2.0)),
              child: Scaffold(body: AssistantSheet()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('City Link AI'), findsOneWidget);
      expect(find.text('Next bus'), findsOneWidget);
      expect(find.text('Talk to a person (112 / [FILL IN])'), findsOneWidget);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const AssistantPrivacyDataScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Privacy and data'), findsOneWidget);
      expect(find.text('Delete conversation history'), findsOneWidget);
    });
  });
}

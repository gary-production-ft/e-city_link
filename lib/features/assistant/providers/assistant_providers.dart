import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/settings_providers.dart';
import '../data/device_speech_services.dart';
import '../data/mock_assistant_repository.dart';
import '../domain/assistant_interfaces.dart';
import '../domain/assistant_models.dart';

final Provider<SpeechRecognizer> speechRecognizerProvider =
    Provider<SpeechRecognizer>((ref) => DeviceSpeechRecognizer());

final Provider<SpeechSynthesizer> speechSynthesizerProvider =
    Provider<SpeechSynthesizer>((ref) => DeviceSpeechSynthesizer());

final Provider<AssistantRepository> assistantRepositoryProvider =
    Provider<AssistantRepository>((ref) => MockAssistantRepository());

class AssistantState {
  const AssistantState({
    this.messages = const <AssistantMessage>[],
    this.orbState = AssistantOrbState.idle,
    this.soundLevel = 0.0,
    this.languageOverride = 'auto',
    this.speechRate = 1.0,
    this.micPermission = MicPermissionStatus.unknown,
    this.liveTranscript = '',
    this.lowConfidencePrompt,
    this.saveTranscriptsOptIn = false,
    this.micConsentGiven = false,
  });

  final List<AssistantMessage> messages;
  final AssistantOrbState orbState;
  final double soundLevel;
  final String languageOverride;
  final double speechRate;
  final MicPermissionStatus micPermission;
  final String liveTranscript;
  final String? lowConfidencePrompt;
  final bool saveTranscriptsOptIn;
  final bool micConsentGiven;

  AssistantState copyWith({
    List<AssistantMessage>? messages,
    AssistantOrbState? orbState,
    double? soundLevel,
    String? languageOverride,
    double? speechRate,
    MicPermissionStatus? micPermission,
    String? liveTranscript,
    String? lowConfidencePrompt,
    bool clearLowConfidence = false,
    bool? saveTranscriptsOptIn,
    bool? micConsentGiven,
  }) {
    return AssistantState(
      messages: messages ?? this.messages,
      orbState: orbState ?? this.orbState,
      soundLevel: soundLevel ?? this.soundLevel,
      languageOverride: languageOverride ?? this.languageOverride,
      speechRate: speechRate ?? this.speechRate,
      micPermission: micPermission ?? this.micPermission,
      liveTranscript: liveTranscript ?? this.liveTranscript,
      lowConfidencePrompt: clearLowConfidence
          ? null
          : (lowConfidencePrompt ?? this.lowConfidencePrompt),
      saveTranscriptsOptIn: saveTranscriptsOptIn ?? this.saveTranscriptsOptIn,
      micConsentGiven: micConsentGiven ?? this.micConsentGiven,
    );
  }
}

class AssistantController extends StateNotifier<AssistantState> {
  AssistantController(this._ref) : super(const AssistantState());

  final Ref _ref;
  StreamSubscription<double>? _levelSub;

  void setLanguageOverride(String code) {
    state = state.copyWith(languageOverride: code);
  }

  void setMicConsent(bool given) {
    state = state.copyWith(micConsentGiven: given);
  }

  void setSaveTranscriptsOptIn(bool value) {
    state = state.copyWith(saveTranscriptsOptIn: value);
  }

  void clearHistory() {
    state = state.copyWith(
      messages: const <AssistantMessage>[],
      liveTranscript: '',
      clearLowConfidence: true,
    );
  }

  Future<void> setSpeechRate(double rate) async {
    final SpeechSynthesizer tts = _ref.read(speechSynthesizerProvider);
    await tts.setSpeechRate(rate);
    state = state.copyWith(speechRate: tts.speechRate);
  }

  Future<void> stopSpeaking() async {
    await _ref.read(speechSynthesizerProvider).stop();
    if (state.orbState == AssistantOrbState.speaking) {
      state = state.copyWith(orbState: AssistantOrbState.idle);
    }
  }

  Future<void> replayMessage(AssistantMessage message) async {
    state = state.copyWith(orbState: AssistantOrbState.speaking);
    await _ref
        .read(speechSynthesizerProvider)
        .speak(message.text, languageCode: message.language);
    if (mounted) {
      state = state.copyWith(orbState: AssistantOrbState.idle);
    }
  }

  Future<void> requestMicAndListen() async {
    final SpeechRecognizer stt = _ref.read(speechRecognizerProvider);
    final MicPermissionStatus perm = await stt.requestPermission();
    state = state.copyWith(micPermission: perm);
    if (perm != MicPermissionStatus.granted) {
      state = state.copyWith(orbState: AssistantOrbState.idle);
      return;
    }

    state = state.copyWith(
      micConsentGiven: true,
      orbState: AssistantOrbState.listening,
      liveTranscript: '',
      clearLowConfidence: true,
    );

    await _levelSub?.cancel();
    _levelSub = stt.soundLevelStream.listen((level) {
      if (mounted) state = state.copyWith(soundLevel: level);
    });

    await for (final SpeechTranscript chunk in stt.startListening(
      languageCode: state.languageOverride,
    )) {
      if (!mounted) break;
      state = state.copyWith(liveTranscript: chunk.text);
      if (chunk.isFinal) {
        await stt.stopListening();
        if (chunk.isLowConfidence) {
          state = state.copyWith(
            orbState: AssistantOrbState.idle,
            lowConfidencePrompt: chunk.text,
          );
        } else {
          await sendMessage(chunk.text);
        }
      }
    }
  }

  Future<void> confirmLowConfidenceTranscript(bool accepted) async {
    final String? prompt = state.lowConfidencePrompt;
    state = state.copyWith(clearLowConfidence: true, liveTranscript: '');
    if (accepted && prompt != null && prompt.isNotEmpty) {
      await sendMessage(prompt);
    }
  }

  Future<void> sendMessage(String rawText) async {
    final String text = rawText.trim();
    if (text.isEmpty) return;

    final String userId = 'u-${DateTime.now().microsecondsSinceEpoch}';
    final String botId = 'a-${DateTime.now().microsecondsSinceEpoch + 1}';

    final AssistantMessage userMsg = AssistantMessage(
      id: userId,
      sender: AssistantSender.user,
      text: text,
      timestamp: DateTime.now(),
      language: state.languageOverride,
    );

    final AssistantMessage streamingMsg = AssistantMessage(
      id: botId,
      sender: AssistantSender.assistant,
      text: '',
      timestamp: DateTime.now(),
      isStreaming: true,
    );

    state = state.copyWith(
      messages: <AssistantMessage>[...state.messages, userMsg, streamingMsg],
      orbState: AssistantOrbState.thinking,
      liveTranscript: '',
      clearLowConfidence: true,
    );

    final bool isOffline = _ref.read(offlineModeProvider);
    final AssistantRepository repo = _ref.read(assistantRepositoryProvider);
    String buffer = '';
    AssistantConfirmation? confirmation;
    List<AssistantAction> actions = const <AssistantAction>[];
    String resolvedLang = 'en';
    bool isEmergency = false;
    bool isOfflineFallback = false;

    await for (final AssistantStreamChunk chunk in repo.sendMessage(
      message: text,
      languageCode: state.languageOverride,
      isOffline: isOffline,
    )) {
      buffer += chunk.delta;
      resolvedLang = chunk.language;
      if (chunk.confirmation != null) confirmation = chunk.confirmation;
      if (chunk.actions.isNotEmpty) actions = chunk.actions;
      if (chunk.isEmergency) isEmergency = true;
      if (chunk.isOfflineFallback) isOfflineFallback = true;

      if (!mounted) return;
      _updateMessage(
        botId,
        AssistantMessage(
          id: botId,
          sender: AssistantSender.assistant,
          text: buffer,
          timestamp: streamingMsg.timestamp,
          language: resolvedLang,
          isStreaming: !chunk.isDone,
          isEmergency: isEmergency,
          isOfflineFallback: isOfflineFallback,
          confirmation: confirmation,
          actions: actions,
        ),
      );
    }

    if (!mounted) return;
    state = state.copyWith(orbState: AssistantOrbState.speaking);
    await _ref
        .read(speechSynthesizerProvider)
        .speak(buffer, languageCode: resolvedLang);
    if (mounted) {
      state = state.copyWith(orbState: AssistantOrbState.idle);
    }
  }

  void resolveConfirmation(String messageId, bool accepted) {
    final List<AssistantMessage> updated = state.messages.map((m) {
      if (m.id != messageId || m.confirmation == null) return m;
      return m.copyWith(
        confirmation: m.confirmation!.copyWith(
          resolved: true,
          accepted: accepted,
        ),
      );
    }).toList();
    state = state.copyWith(messages: updated);
  }

  void _updateMessage(String id, AssistantMessage replacement) {
    final List<AssistantMessage> updated = state.messages
        .map((m) => m.id == id ? replacement : m)
        .toList();
    state = state.copyWith(messages: updated);
  }

  @override
  void dispose() {
    _levelSub?.cancel();
    super.dispose();
  }
}

final StateNotifierProvider<AssistantController, AssistantState>
    assistantControllerProvider =
    StateNotifierProvider<AssistantController, AssistantState>(
  AssistantController.new,
);

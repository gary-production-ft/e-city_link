import 'dart:async';

import '../domain/assistant_interfaces.dart';
import '../domain/assistant_models.dart';

// MOCK: In-memory fakes for P0 demo and deterministic automated tests.
// Replace with speech_to_text and flutter_tts adapters in P1.
class FakeSpeechRecognizer implements SpeechRecognizer {
  FakeSpeechRecognizer({
    this.permission = MicPermissionStatus.granted,
    this.scriptedTranscript = 'Next bus from CBS',
    this.scriptedConfidence = 0.92,
  });

  MicPermissionStatus permission;
  String scriptedTranscript;
  double scriptedConfidence;

  final StreamController<double> _levelController =
      StreamController<double>.broadcast();

  @override
  Future<MicPermissionStatus> checkPermission() async => permission;

  @override
  Future<MicPermissionStatus> requestPermission() async => permission;

  @override
  Stream<double> get soundLevelStream => _levelController.stream;

  @override
  Stream<SpeechTranscript> startListening({
    required String languageCode,
    List<String> placeHints = kNashikPlaceHints,
  }) async* {
    _levelController.add(0.45);
    yield SpeechTranscript(
      text: scriptedTranscript.split(' ').take(2).join(' '),
      confidence: scriptedConfidence,
      isFinal: false,
    );
    _levelController.add(0.82);
    yield SpeechTranscript(
      text: scriptedTranscript,
      confidence: scriptedConfidence,
      isFinal: true,
    );
    _levelController.add(0.0);
  }

  @override
  Future<void> stopListening() async {
    _levelController.add(0.0);
  }
}

class FakeSpeechSynthesizer implements SpeechSynthesizer {
  double _rate = 1.0;
  String? lastSpokenText;
  String? lastLanguageCode;
  bool isSpeaking = false;

  @override
  double get speechRate => _rate;

  @override
  Future<void> setSpeechRate(double rate) async {
    _rate = rate.clamp(0.75, 1.5);
  }

  @override
  Future<void> speak(String text, {required String languageCode}) async {
    lastSpokenText = text;
    lastLanguageCode = languageCode;
    isSpeaking = true;
    await Future<void>.delayed(Duration.zero);
    isSpeaking = false;
  }

  @override
  Future<void> stop() async {
    isSpeaking = false;
  }
}

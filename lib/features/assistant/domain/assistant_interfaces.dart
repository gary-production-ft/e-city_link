import 'assistant_models.dart';

/// Place-name hints to improve speech recognition for Nashik stops.
const List<String> kNashikPlaceHints = <String>[
  'CBS',
  'Central Bus Stand',
  'College Road',
  'Panchavati',
  'Dwarka Circle',
  'Nashik Road',
  'Shalimar Chowk',
  'Mumbai Naka',
  'Satpur',
  '401E',
  '204A',
  '101',
];

abstract interface class SpeechRecognizer {
  Future<MicPermissionStatus> checkPermission();
  Future<MicPermissionStatus> requestPermission();
  Stream<double> get soundLevelStream;
  Stream<SpeechTranscript> startListening({
    required String languageCode,
    List<String> placeHints,
  });
  Future<void> stopListening();
}

abstract interface class SpeechSynthesizer {
  double get speechRate;
  Future<void> setSpeechRate(double rate);
  Future<void> speak(String text, {required String languageCode});
  Future<void> stop();
}

abstract interface class AssistantRepository {
  Stream<AssistantStreamChunk> sendMessage({
    required String message,
    required String languageCode,
    required bool isOffline,
  });
}

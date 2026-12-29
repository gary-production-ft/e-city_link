import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../domain/assistant_interfaces.dart';
import '../domain/assistant_models.dart';

class DeviceSpeechRecognizer implements SpeechRecognizer {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final StreamController<double> _soundLevelController =
      StreamController<double>.broadcast();
  bool _initialized = false;
  StreamController<SpeechTranscript>? _controller;

  @override
  Stream<double> get soundLevelStream => _soundLevelController.stream;

  @override
  Future<MicPermissionStatus> checkPermission() async {
    try {
      final bool hasPerm = await _speech.hasPermission;
      return hasPerm
          ? MicPermissionStatus.granted
          : MicPermissionStatus.denied;
    } catch (_) {
      return MicPermissionStatus.denied;
    }
  }

  @override
  Future<MicPermissionStatus> requestPermission() async {
    try {
      _initialized = await _speech.initialize();
      return _initialized
          ? MicPermissionStatus.granted
          : MicPermissionStatus.denied;
    } catch (_) {
      return MicPermissionStatus.denied;
    }
  }

  @override
  Stream<SpeechTranscript> startListening({
    required String languageCode,
    List<String> placeHints = const <String>[],
  }) {
    _controller?.close();
    final StreamController<SpeechTranscript> controller =
        StreamController<SpeechTranscript>();
    _controller = controller;

    () async {
      try {
        if (!_initialized) {
          _initialized = await _speech.initialize();
        }
        if (!_initialized) {
          await controller.close();
          return;
        }

        final String localeId = switch (languageCode) {
          'mr' => 'mr_IN',
          'hi' => 'hi_IN',
          _ => 'en_IN',
        };

        await _speech.listen(
          localeId: localeId,
          listenOptions: stt.SpeechListenOptions(
            cancelOnError: true,
          ),
          onSoundLevelChange: (level) {
            if (!_soundLevelController.isClosed) {
              _soundLevelController.add(level);
            }
          },
          onResult: (result) {
            if (controller.isClosed) return;
            controller.add(
              SpeechTranscript(
                text: result.recognizedWords,
                confidence: result.confidence > 0 ? result.confidence : 0.85,
                isFinal: result.finalResult,
              ),
            );
            if (result.finalResult) {
              controller.close();
            }
          },
        );
      } catch (_) {
        if (!controller.isClosed) {
          await controller.close();
        }
      }
    }();

    return controller.stream;
  }

  @override
  Future<void> stopListening() async {
    try {
      await _speech.stop();
    } catch (_) {}
    await _controller?.close();
    _controller = null;
  }
}

class DeviceSpeechSynthesizer implements SpeechSynthesizer {
  final FlutterTts _tts = FlutterTts();
  double _rate = 1.0;

  @override
  double get speechRate => _rate;

  @override
  Future<void> setSpeechRate(double rate) async {
    _rate = rate.clamp(0.5, 1.5);
    try {
      await _tts.setSpeechRate(_rate * 0.5);
    } catch (_) {}
  }

  @override
  Future<void> speak(String text, {required String languageCode}) async {
    final String locale = switch (languageCode) {
      'mr' => 'mr-IN',
      'hi' => 'hi-IN',
      _ => 'en-IN',
    };
    try {
      await _tts.setLanguage(locale);
      await _tts.setSpeechRate(_rate * 0.5);
      await _tts.speak(text);
    } catch (_) {}
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}

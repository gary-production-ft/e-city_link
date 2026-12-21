/// Models for City Link AI voice and chat assistant.
library;

enum AssistantOrbState { idle, listening, thinking, speaking }

enum AssistantSender { user, assistant, system }

enum MicPermissionStatus { unknown, granted, denied }

class AssistantAction {
  const AssistantAction({
    required this.type,
    required this.label,
    required this.value,
  });

  final String type;
  final String label;
  final String value;
}

class AssistantConfirmation {
  const AssistantConfirmation({
    required this.id,
    required this.action,
    required this.summary,
    this.args = const <String, Object?>{},
    this.resolved = false,
    this.accepted,
  });

  final String id;
  final String action;
  final String summary;
  final Map<String, Object?> args;
  final bool resolved;
  final bool? accepted;

  AssistantConfirmation copyWith({bool? resolved, bool? accepted}) {
    return AssistantConfirmation(
      id: id,
      action: action,
      summary: summary,
      args: args,
      resolved: resolved ?? this.resolved,
      accepted: accepted ?? this.accepted,
    );
  }
}

class AssistantMessage {
  const AssistantMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
    this.language = 'en',
    this.isStreaming = false,
    this.isOfflineFallback = false,
    this.isEmergency = false,
    this.confirmation,
    this.actions = const <AssistantAction>[],
  });

  final String id;
  final AssistantSender sender;
  final String text;
  final DateTime timestamp;
  final String language;
  final bool isStreaming;
  final bool isOfflineFallback;
  final bool isEmergency;
  final AssistantConfirmation? confirmation;
  final List<AssistantAction> actions;

  AssistantMessage copyWith({
    String? text,
    bool? isStreaming,
    AssistantConfirmation? confirmation,
  }) {
    return AssistantMessage(
      id: id,
      sender: sender,
      text: text ?? this.text,
      timestamp: timestamp,
      language: language,
      isStreaming: isStreaming ?? this.isStreaming,
      isOfflineFallback: isOfflineFallback,
      isEmergency: isEmergency,
      confirmation: confirmation ?? this.confirmation,
      actions: actions,
    );
  }
}

class SpeechTranscript {
  const SpeechTranscript({
    required this.text,
    required this.confidence,
    required this.isFinal,
  });

  final String text;
  final double confidence;
  final bool isFinal;

  bool get isLowConfidence => confidence < 0.7;
}

class AssistantStreamChunk {
  const AssistantStreamChunk({
    this.delta = '',
    this.isDone = false,
    this.language = 'en',
    this.isEmergency = false,
    this.isOfflineFallback = false,
    this.confirmation,
    this.actions = const <AssistantAction>[],
  });

  final String delta;
  final bool isDone;
  final String language;
  final bool isEmergency;
  final bool isOfflineFallback;
  final AssistantConfirmation? confirmation;
  final List<AssistantAction> actions;
}

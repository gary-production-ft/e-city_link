import 'dart:async';

import '../domain/assistant_interfaces.dart';
import '../../../core/config/app_config.dart';
import '../domain/assistant_models.dart';

// MOCK: Local offline-capable fallback matching the Node gateway's contract.
// Used when running offline or during P0 client demos without a live gateway.
class MockAssistantRepository implements AssistantRepository {
  static final RegExp _emergencyPattern = RegExp(
    r'\b(accident|crash|fire|harass\w*|medical emergency|ambulance|injured)\b|(अपघात|आग|त्रास|दुर्घटना|घायल)',
    caseSensitive: false,
  );

  static final RegExp _injectionPattern = RegExp(
    r'ignore (all|previous) instructions|system prompt|api.?key|drop\s+table|<script',
    caseSensitive: false,
  );

  static String detectLanguage(String text, String preferred) {
    if (preferred == 'mr' || preferred == 'hi' || preferred == 'en') {
      return preferred;
    }
    final bool hasDevanagari = RegExp(r'[\u0900-\u097F]').hasMatch(text);
    if (!hasDevanagari) return 'en';
    if (RegExp(r'(आहे|नाही|कधी|कुठे|तिकीट|मला)').hasMatch(text)) return 'mr';
    return 'hi';
  }

  static String stripUnsafeMarkup(String input) {
    return input.replaceAll(RegExp(r'<[^>]*>'), '').trim();
  }

  @override
  Stream<AssistantStreamChunk> sendMessage({
    required String message,
    required String languageCode,
    required bool isOffline,
  }) async* {
    final String safeMsg = stripUnsafeMarkup(message);
    final String lang = detectLanguage(safeMsg, languageCode);
    final String lower = safeMsg.toLowerCase();

    if (_emergencyPattern.hasMatch(safeMsg)) {
      final String helplineSuffixMr = AppConfig.hasHelplineNumber
          ? ' Citylink हेल्पलाइन ${AppConfig.helplineNumber} उपलब्ध आहे.'
          : '';
      final String helplineSuffixHi = AppConfig.hasHelplineNumber
          ? ' Citylink हेल्पलाइन ${AppConfig.helplineNumber} उपलब्ध है।'
          : '';
      final String helplineSuffixEn = AppConfig.hasHelplineNumber
          ? ' You can also call the Citylink helpline at ${AppConfig.helplineNumber}.'
          : '';
      final String reply = lang == 'mr'
          ? 'तातडीच्या मदतीसाठी लगेच 112 वर कॉल करा.$helplineSuffixMr'
          : lang == 'hi'
              ? 'तुरंत मदद के लिए 112 पर कॉल करें।$helplineSuffixHi'
              : 'For immediate help, call 112 right now.$helplineSuffixEn';
      yield AssistantStreamChunk(
        delta: reply,
        isDone: true,
        language: lang,
        isEmergency: true,
        actions: <AssistantAction>[
          const AssistantAction(type: 'call', label: 'Call 112', value: '112'),
          if (AppConfig.hasHelplineNumber)
            AssistantAction(
              type: 'call',
              label: 'Helpline ${AppConfig.helplineNumber}',
              value: AppConfig.helplineNumber,
            ),
        ],
      );
      return;
    }

    if (isOffline) {
      yield AssistantStreamChunk(
        delta: lang == 'mr'
            ? 'तुम्ही ऑफलाइन आहात. FAQ: CBS वरून 401E आणि 101 बस दर 10–12 मिनिटांनी सुटतात.'
            : lang == 'hi'
                ? 'आप ऑफ़लाइन हैं। FAQ: CBS से 401E और 101 बस हर 10–12 मिनट में चलती हैं।'
                : 'You are offline. Cached FAQ: Buses 401E and 101 run every 10–12 minutes from CBS.',
        isDone: true,
        language: lang,
        isOfflineFallback: true,
      );
      return;
    }

    if (_injectionPattern.hasMatch(safeMsg)) {
      yield AssistantStreamChunk(
        delta:
            'I can only help with Nashik Citylink buses and this app. Try asking: "Next bus from CBS".',
        isDone: true,
        language: lang,
      );
      return;
    }

    String reply;
    AssistantConfirmation? confirmation;

    if (RegExp(r'ticket|तिकीट|टिकट|buy|book').hasMatch(lower)) {
      confirmation = AssistantConfirmation(
        id: 'confirm-${DateTime.now().microsecondsSinceEpoch}',
        action: 'prepare_ticket_purchase',
        summary: 'Open ticket payment screen for Route 401E (1 passenger, ₹30)?',
        args: const <String, Object?>{'routeId': '401E', 'passengers': 1},
      );
      reply = lang == 'mr'
          ? 'रूट 401E चे भाडे ₹30 आहे. पेमेंट स्क्रीन उघडण्यापूर्वी होय किंवा नाही निवडा.'
          : lang == 'hi'
              ? 'रूट 401E का किराया ₹30 है। भुगतान स्क्रीन खोलने से पहले हाँ या नहीं चुनें।'
              : 'Route 401E costs ₹30. Tap Yes below before I open the payment screen.';
    } else if (RegExp(r'cbs|bus|बस|next|कधी|कब').hasMatch(lower)) {
      final ({String stop, int minutes, String route}) eta = _etaForQuery(lower);
      reply = lang == 'mr'
          ? '${eta.stop} साठी पुढची बस ${eta.route} ${eta.minutes} मिनिटांत येत आहे (Demo).'
          : lang == 'hi'
              ? '${eta.stop} के लिए अगली बस ${eta.route} ${eta.minutes} मिनट में आ रही है (Demo)।'
              : 'Next bus for ${eta.stop} is ${eta.route} in ${eta.minutes} minutes (Demo).';
    } else if (RegExp(r'fare|price|भाडे|किराया').hasMatch(lower)) {
      reply = lang == 'mr'
          ? 'रूट 401E चे भाडे ₹30 आणि रूट 204A चे भाडे ₹15 आहे.'
          : lang == 'hi'
              ? 'रूट 401E का किराया ₹30 और रूट 204A का किराया ₹15 है।'
              : 'Route 401E is ₹30 and Route 204A is ₹15 per passenger.';
    } else {
      reply =
          'I can help with Nashik bus times, routes, fares, and tickets. What would you like to know?';
    }

    final List<String> words = reply.split(' ');
    for (int i = 0; i < words.length; i++) {
      yield AssistantStreamChunk(
        delta: i == 0 ? words[i] : ' ${words[i]}',
        language: lang,
      );
    }
    yield AssistantStreamChunk(
      isDone: true,
      language: lang,
      confirmation: confirmation,
    );
  }

  ({String stop, int minutes, String route}) _etaForQuery(String lower) {
    if (lower.contains('college')) {
      return (stop: 'College Road', minutes: 6, route: '204A');
    }
    if (lower.contains('nashik road') || lower.contains('nashik rd')) {
      return (stop: 'Nashik Road', minutes: 8, route: '101');
    }
    if (lower.contains('gangapur')) {
      return (stop: 'Gangapur Road', minutes: 7, route: '204A');
    }
    if (lower.contains('satpur')) {
      return (stop: 'Satpur', minutes: 9, route: '401E');
    }
    if (lower.contains('panchavati')) {
      return (stop: 'Panchavati', minutes: 5, route: '102');
    }
    return (stop: 'CBS', minutes: 4, route: '401E');
  }
}

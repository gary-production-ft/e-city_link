import 'package:flutter_test/flutter_test.dart';
import 'package:nashik_transit/core/config/app_config.dart';
import 'package:nashik_transit/features/assistant/data/mock_assistant_repository.dart';

void main() {
  test('Helpline is hidden when HELPLINE_NUMBER is not configured', () async {
    expect(AppConfig.hasHelplineNumber, isFalse);

    final MockAssistantRepository repo = MockAssistantRepository();
    final chunks = await repo
        .sendMessage(
          message: 'emergency help',
          languageCode: 'en',
          isOffline: false,
        )
        .toList();

    final String fullReply = chunks.map((c) => c.delta).join();
    expect(fullReply, isNot(contains('[FILL IN]')));
    expect(
      chunks.last.actions.any((a) => a.value.contains('FILL IN')),
      isFalse,
    );
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/services/realtime_service.dart';

void main() {
  group('chat realtime payloads', () {
    test('parses a created message', () {
      final update = ChatMessageUpdate.fromHub({
        'id': 'message-1',
        'roomId': 'room-1',
        'senderUserId': 'user-1',
        'body': 'مساء الخير',
        'createdAtUtc': '2026-12-10T10:00:00Z',
      });

      expect(update, isNotNull);
      expect(update!.body, 'مساء الخير');
      expect(update.createdAtUtc.isUtc, isTrue);
    });

    test('rejects malformed deleted payloads', () {
      expect(ChatMessageDeletedUpdate.fromHub({'roomId': 'room-1'}), isNull);
    });

    test('parses a global ban without a room', () {
      final update = ChatUserBannedUpdate.fromHub({'userId': 'user-1'});

      expect(update, isNotNull);
      expect(update!.roomId, isNull);
    });
  });
}

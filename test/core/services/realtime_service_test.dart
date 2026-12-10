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

    test('parses a scoped reaction update', () {
      final update = ChatReactionUpdate.fromHub({
        'messageId': 'message-1',
        'roomId': 'room-1',
        'userId': 'user-2',
        'isGlobal': false,
        'teamId': 'team-1',
        'reaction': '❤️',
        'items': [
          {'reaction': '❤️', 'count': 2, 'reactedByMe': true},
        ],
      });

      expect(update, isNotNull);
      expect(update!.teamId, 'team-1');
      expect(update.items.single.count, 2);
    });

    test('parses typing state with display name', () {
      final update = ChatTypingUpdate.fromHub({
        'roomId': 'room-1',
        'userId': 'user-2',
        'displayName': 'أحمد',
        'isTyping': true,
        'isGlobal': true,
      });

      expect(update, isNotNull);
      expect(update!.displayName, 'أحمد');
      expect(update.isTyping, isTrue);
    });
  });
}

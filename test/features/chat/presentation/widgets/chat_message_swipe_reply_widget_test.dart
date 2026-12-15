import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/features/chat/presentation/widgets/chat_message_swipe_reply_widget.dart';

void main() {
  testWidgets('swiping a message right triggers reply', (tester) async {
    var replyCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChatMessageSwipeReplyWidget(
            onReply: () => replyCount++,
            child: Container(
              key: const ValueKey('message'),
              height: 72,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );

    await tester.drag(
      find.byKey(const ValueKey('message')),
      const Offset(80, 0),
    );
    await tester.pumpAndSettle();

    expect(replyCount, 1);
  });
}

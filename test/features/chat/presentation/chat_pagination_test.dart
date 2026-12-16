import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mal3abk/core/services/realtime_service.dart';
import 'package:mal3abk/core/utils/cairo_time.dart';
import 'package:mal3abk/features/chat/data/apis/chat_api_service.dart';
import 'package:mal3abk/features/chat/data/models/chat_message_model.dart';
import 'package:mal3abk/features/chat/data/models/chat_message_page_model.dart';
import 'package:mal3abk/features/chat/presentation/cubit/global_chat_cubit.dart';
import 'package:mal3abk/features/chat/presentation/widgets/chat_message_list.dart';
import 'package:mocktail/mocktail.dart';

class _ChatApiMock extends Mock implements ChatApiService {}

class _RealtimeMock extends Mock implements RealtimeService {}

void main() {
  setUpAll(() async {
    CairoTime.initialize();
    await initializeDateFormatting('en');
    await initializeDateFormatting('fr');
  });

  group('global chat pagination', () {
    late _ChatApiMock api;
    late _RealtimeMock realtime;

    setUp(() {
      api = _ChatApiMock();
      realtime = _RealtimeMock();
      when(
        () => realtime.chatMessageUpdates,
      ).thenAnswer((_) => const Stream<ChatMessageUpdate>.empty());
      when(
        () => realtime.chatMessageDeletedUpdates,
      ).thenAnswer((_) => const Stream<ChatMessageDeletedUpdate>.empty());
      when(
        () => realtime.chatUserBannedUpdates,
      ).thenAnswer((_) => const Stream<ChatUserBannedUpdate>.empty());
      when(
        () => realtime.chatReactionUpdates,
      ).thenAnswer((_) => const Stream<ChatReactionUpdate>.empty());
      when(
        () => realtime.chatTypingUpdates,
      ).thenAnswer((_) => const Stream<ChatTypingUpdate>.empty());
      when(
        () => api.getGlobalMute(),
      ).thenAnswer((_) async => const ChatMuteModel(isMuted: false));
      when(() => api.markGlobalRead()).thenAnswer((_) async {});
      when(() => realtime.joinGlobalChat()).thenAnswer((_) async {});
    });

    test(
      'loads newest first and prepends only unique older messages',
      () async {
        final newest = _message('newest', 'newest message');
        final middle = _message('middle', 'middle message');
        final oldest = _message('oldest', 'oldest message');
        final cursorUtc = middle.createdAtUtc.subtract(
          const Duration(seconds: 1),
        );

        when(() => api.getGlobalMessages(pageSize: 20)).thenAnswer(
          (_) async => ChatMessagePageModel(
            // The API returns newest -> oldest.
            items: [newest, middle],
            nextBeforeUtc: cursorUtc,
            nextBeforeId: 'cursor-1',
          ),
        );
        when(
          () => api.getGlobalMessages(
            beforeUtc: cursorUtc.toIso8601String(),
            beforeId: 'cursor-1',
            pageSize: 20,
          ),
        ).thenAnswer(
          (_) async => ChatMessagePageModel(
            // The duplicate protects against an overlapping page boundary.
            items: [middle, oldest],
          ),
        );

        final cubit = GlobalChatCubit(api: api, realtime: realtime);
        addTearDown(cubit.close);

        await cubit.load();
        expect(cubit.state.messages.map((message) => message.id), [
          'middle',
          'newest',
        ]);
        expect(cubit.state.hasMore, isTrue);

        await cubit.loadOlder();
        expect(cubit.state.messages.map((message) => message.id), [
          'oldest',
          'middle',
          'newest',
        ]);
        expect(
          cubit.state.messages.map((message) => message.id).toSet(),
          hasLength(3),
        );
        expect(cubit.state.hasMore, isFalse);
        expect(cubit.state.isLoadingMore, isFalse);
        verify(
          () => api.getGlobalMessages(
            beforeUtc: cursorUtc.toIso8601String(),
            beforeId: 'cursor-1',
            pageSize: 20,
          ),
        ).called(1);
      },
    );
  });

  testWidgets('keeps the newest message at the bottom of the viewport', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    final messages = [
      _message('oldest', 'oldest message'),
      _message('middle', 'middle message'),
      _message('newest', 'newest message'),
    ];

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(800, 600),
        child: MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 320,
              child: ChatMessageList(
                messages: messages,
                isLoading: false,
                isLoadingMore: false,
                error: null,
                scrollController: controller,
                locale: 'fr',
                emptyTitle: 'empty',
                emptySubtitle: 'empty',
                onRetry: () {},
                onAction: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 450));

    final oldestY = tester.getCenter(find.text('oldest message')).dy;
    final newestY = tester.getCenter(find.text('newest message')).dy;
    expect(newestY, greaterThan(oldestY));
    expect(controller.offset, 0);
  });
}

ChatMessageModel _message(String id, String body) => ChatMessageModel(
  id: id,
  roomId: 'global',
  senderUserId: 'sender-$id',
  senderName: 'Sender',
  isMine: true,
  body: body,
  createdAtUtc: DateTime.utc(
    2026,
    12,
    16,
    10,
    int.parse(
      id == 'newest'
          ? '2'
          : id == 'middle'
          ? '1'
          : '0',
    ),
  ),
  isDeleted: false,
);

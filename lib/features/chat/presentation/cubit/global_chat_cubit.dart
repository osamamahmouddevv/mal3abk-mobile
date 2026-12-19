import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/realtime_service.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../data/apis/chat_api_service.dart';
import '../../data/models/chat_message_model.dart';
import '../../data/models/report_chat_message_request.dart';
import '../../data/models/send_chat_message_request.dart';

class GlobalChatState {
  const GlobalChatState({
    this.messages = const [],
    this.isLoading = false,
    this.isSending = false,
    this.isMuted = false,
    this.isTeamMuted = false,
    this.isLoadingMore = false,
    this.hasMore = false,
    this.replyTo,
    this.error,
    this.typingUserName,
  });

  final List<ChatMessageModel> messages;
  final bool isLoading;
  final bool isSending;
  final bool isMuted;
  final bool isTeamMuted;
  final bool isLoadingMore;
  final bool hasMore;
  final ChatMessageModel? replyTo;
  final String? error;
  final String? typingUserName;

  GlobalChatState copyWith({
    List<ChatMessageModel>? messages,
    bool? isLoading,
    bool? isSending,
    bool? isMuted,
    bool? isTeamMuted,
    bool? isLoadingMore,
    bool? hasMore,
    ChatMessageModel? replyTo,
    bool clearReply = false,
    String? error,
    bool clearError = false,
    String? typingUserName,
    bool clearTypingUser = false,
  }) => GlobalChatState(
    messages: messages ?? this.messages,
    isLoading: isLoading ?? this.isLoading,
    isSending: isSending ?? this.isSending,
    isMuted: isMuted ?? this.isMuted,
    isTeamMuted: isTeamMuted ?? this.isTeamMuted,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    hasMore: hasMore ?? this.hasMore,
    replyTo: clearReply ? null : replyTo ?? this.replyTo,
    error: clearError ? null : error ?? this.error,
    typingUserName: clearTypingUser
        ? null
        : typingUserName ?? this.typingUserName,
  );
}

class GlobalChatCubit extends Cubit<GlobalChatState>
    with SafeEmitCubitMixin<GlobalChatState> {
  GlobalChatCubit({required this.api, required this.realtime})
    : super(const GlobalChatState()) {
    _messageSubscription = realtime.chatMessageUpdates.listen(_onCreated);
    _deletedSubscription = realtime.chatMessageDeletedUpdates.listen(
      _onDeleted,
    );
    _bannedSubscription = realtime.chatUserBannedUpdates.listen(_onBanned);
    _reactionSubscription = realtime.chatReactionUpdates.listen(_onReaction);
    _typingSubscription = realtime.chatTypingUpdates.listen(_onTyping);
    _readSubscription = realtime.chatRoomReadUpdates.listen(_onRoomRead);
  }

  final ChatApiService api;
  final RealtimeService realtime;
  late final StreamSubscription<ChatMessageUpdate> _messageSubscription;
  late final StreamSubscription<ChatMessageDeletedUpdate> _deletedSubscription;
  late final StreamSubscription<ChatUserBannedUpdate> _bannedSubscription;
  late final StreamSubscription<ChatReactionUpdate> _reactionSubscription;
  late final StreamSubscription<ChatTypingUpdate> _typingSubscription;
  late final StreamSubscription<ChatRoomReadUpdate> _readSubscription;
  final Map<String, DateTime> _liveReaders = {};
  DateTime? _nextBeforeUtc;
  String? _nextBeforeId;

  Future<void> load({String? teamId}) async {
    _nextBeforeUtc = null;
    _nextBeforeId = null;
    emitIfOpen(
      state.copyWith(
        messages: const [],
        isLoading: true,
        isTeamMuted: false,
        hasMore: false,
        clearError: true,
      ),
    );
    try {
      final page = await api.getGlobalMessages(pageSize: 20);
      final mute = await api.getGlobalMute();
      final teamMute = teamId == null ? null : await api.getTeamMute(teamId);
      emitIfOpen(
        state.copyWith(
          messages: page.items.reversed.toList(),
          isLoading: false,
          isMuted: mute.isMuted,
          isTeamMuted: teamMute?.isMuted ?? false,
          hasMore: page.nextBeforeUtc != null && page.nextBeforeId != null,
        ),
      );
      _nextBeforeUtc = page.nextBeforeUtc;
      _nextBeforeId = page.nextBeforeId;
      await api.markGlobalRead();
      await realtime.joinGlobalChat();
    } catch (_) {
      emitIfOpen(
        state.copyWith(isLoading: false, error: 'chat.errors.load_global'),
      );
    }
  }

  Future<void> loadOlder() async {
    if (state.isLoadingMore ||
        !state.hasMore ||
        _nextBeforeUtc == null ||
        _nextBeforeId == null) {
      return;
    }
    emitIfOpen(state.copyWith(isLoadingMore: true));
    try {
      final page = await api.getGlobalMessages(
        beforeUtc: _nextBeforeUtc!.toIso8601String(),
        beforeId: _nextBeforeId,
        pageSize: 20,
      );
      final previousBeforeUtc = _nextBeforeUtc;
      final previousBeforeId = _nextBeforeId;
      final existingIds = state.messages.map((message) => message.id).toSet();
      final older = page.items.reversed
          .where((message) => existingIds.add(message.id))
          .toList(growable: false);
      final hasCursor = page.nextBeforeUtc != null && page.nextBeforeId != null;
      final cursorAdvanced =
          page.nextBeforeUtc != previousBeforeUtc ||
          page.nextBeforeId != previousBeforeId;
      emitIfOpen(
        state.copyWith(
          messages: [...older, ...state.messages],
          isLoadingMore: false,
          hasMore: hasCursor && cursorAdvanced,
        ),
      );
      _nextBeforeUtc = page.nextBeforeUtc;
      _nextBeforeId = page.nextBeforeId;
    } catch (_) {
      emitIfOpen(state.copyWith(isLoadingMore: false));
    }
  }

  Future<void> toggleReaction(ChatMessageModel message, String reaction) async {
    final current = message.reactions
        .where((item) => item.reactedByMe)
        .firstOrNull;
    final result = current?.reaction == reaction
        ? await api.clearReaction(message.id)
        : await api.setReaction(message.id, reaction);
    emitIfOpen(
      state.copyWith(
        messages: [
          for (final item in state.messages)
            if (item.id == message.id)
              item.copyWithReactions(result.items)
            else
              item,
        ],
      ),
    );
  }

  void setTyping(bool value) => realtime.sendGlobalTyping(value);

  void replyTo(ChatMessageModel message) =>
      emitIfOpen(state.copyWith(replyTo: message));

  void clearReply() => emitIfOpen(state.copyWith(clearReply: true));

  Future<bool> reportMessage(ChatMessageModel message) async {
    try {
      await api.reportMessage(
        message.id,
        const ReportChatMessageRequest(reason: 'رسالة مخالفة لسياسات الشات'),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  void _onReaction(ChatReactionUpdate update) {
    if (update.isGlobal) {
      emitIfOpen(
        state.copyWith(
          messages: [
            for (final message in state.messages)
              if (message.id == update.messageId)
                message.copyWithReactions([
                  for (final item in update.items)
                    ChatReactionModel(
                      reaction: item.reaction,
                      count: item.count,
                      reactedByMe: item.reactedByMe,
                    ),
                ])
              else
                message,
          ],
        ),
      );
    }
  }

  void _onTyping(ChatTypingUpdate update) {
    if (update.isGlobal) {
      emitIfOpen(
        state.copyWith(
          typingUserName: update.isTyping ? update.displayName : null,
          clearTypingUser: !update.isTyping,
        ),
      );
    }
  }

  Future<void> toggleMute() async {
    if (state.isMuted) {
      await api.clearGlobalMute();
      emitIfOpen(state.copyWith(isMuted: false));
    } else {
      final mute = await api.setGlobalMute();
      emitIfOpen(state.copyWith(isMuted: mute.isMuted));
    }
  }

  Future<void> toggleTeamMute(String teamId) async {
    if (state.isTeamMuted) {
      await api.clearTeamMute(teamId);
      emitIfOpen(state.copyWith(isTeamMuted: false));
    } else {
      final mute = await api.setTeamMute(teamId);
      emitIfOpen(state.copyWith(isTeamMuted: mute.isMuted));
    }
  }

  Future<void> send(String body) async {
    final text = body.trim();
    if (text.isEmpty || state.isSending) return;
    emitIfOpen(state.copyWith(isSending: true, clearError: true));
    try {
      final message = await api.sendGlobalMessage(
        SendChatMessageRequest(body: text, replyToMessageId: state.replyTo?.id),
      );
      _onCreated(
        ChatMessageUpdate(
          id: message.id,
          roomId: message.roomId,
          senderUserId: message.senderUserId,
          senderName: message.senderName,
          isMine: true,
          body: message.body,
          createdAtUtc: message.createdAtUtc,
          isGlobal: true,
          replyToMessageId: message.replyToMessageId,
          mentions: message.mentions
              .map(
                (mention) => ChatMentionUpdate(
                  targetId: mention.targetId,
                  type: mention.type,
                ),
              )
              .toList(growable: false),
        ),
      );
      emitIfOpen(state.copyWith(isSending: false, clearReply: true));
    } catch (_) {
      emitIfOpen(state.copyWith(isSending: false, error: 'chat.errors.send'));
    }
  }

  void _onCreated(ChatMessageUpdate update) {
    if (!update.isGlobal ||
        state.messages.any((message) => message.id == update.id)) {
      return;
    }
    emitIfOpen(
      state.copyWith(
        messages: [
          ...state.messages,
          ChatMessageModel(
            id: update.id,
            roomId: update.roomId,
            senderUserId: update.senderUserId,
            senderName: update.senderName,
            isMine: update.isMine,
            body: update.body,
            createdAtUtc: update.createdAtUtc,
            isDeleted: false,
            replyToMessageId: update.replyToMessageId,
            mentions: update.mentions
                .map(
                  (mention) => ChatMentionModel(
                    targetId: mention.targetId,
                    type: mention.type,
                  ),
                )
                .toList(growable: false),
          ),
        ],
      ),
    );
    if (!update.isMine) {
      unawaited(api.markGlobalRead().catchError((_) {}));
    }
  }

  void _onRoomRead(ChatRoomReadUpdate update) {
    if (!update.isGlobal) return;
    final previousReadAt = _liveReaders[update.readerUserId];
    if (previousReadAt != null && !update.readAtUtc.isAfter(previousReadAt)) {
      return;
    }
    _liveReaders[update.readerUserId] = update.readAtUtc;

    var changed = false;
    final updated = state.messages.map((message) {
      if (!message.isMine ||
          message.senderUserId == update.readerUserId ||
          message.createdAtUtc.isAfter(update.readAtUtc)) {
        return message;
      }
      if (previousReadAt != null &&
          !message.createdAtUtc.isAfter(previousReadAt)) {
        return message;
      }
      changed = true;
      return message.copyWithSeenCount(message.seenCount + 1);
    }).toList();

    if (changed) {
      emitIfOpen(state.copyWith(messages: updated));
    }
  }

  void _onDeleted(ChatMessageDeletedUpdate update) {
    final messages = state.messages
        .where((message) => message.id != update.messageId)
        .toList();
    if (messages.length != state.messages.length) {
      emitIfOpen(state.copyWith(messages: messages));
    }
  }

  void _onBanned(ChatUserBannedUpdate update) {
    if (update.roomId == null) {
      emitIfOpen(state.copyWith(error: 'chat.errors.banned'));
    }
  }

  @override
  Future<void> close() async {
    await _messageSubscription.cancel();
    await _deletedSubscription.cancel();
    await _bannedSubscription.cancel();
    await _reactionSubscription.cancel();
    await _typingSubscription.cancel();
    await _readSubscription.cancel();
    return super.close();
  }
}

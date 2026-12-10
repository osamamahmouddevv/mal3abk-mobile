import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/realtime_service.dart';
import '../../data/apis/chat_api_service.dart';
import '../../data/models/chat_message_model.dart';
import '../../data/models/send_chat_message_request.dart';

class GlobalChatState {
  const GlobalChatState({
    this.messages = const [],
    this.isLoading = false,
    this.isSending = false,
    this.isMuted = false,
    this.error,
  });

  final List<ChatMessageModel> messages;
  final bool isLoading;
  final bool isSending;
  final bool isMuted;
  final String? error;

  GlobalChatState copyWith({
    List<ChatMessageModel>? messages,
    bool? isLoading,
    bool? isSending,
    bool? isMuted,
    String? error,
    bool clearError = false,
  }) => GlobalChatState(
    messages: messages ?? this.messages,
    isLoading: isLoading ?? this.isLoading,
    isSending: isSending ?? this.isSending,
    isMuted: isMuted ?? this.isMuted,
    error: clearError ? null : error ?? this.error,
  );
}

class GlobalChatCubit extends Cubit<GlobalChatState> {
  GlobalChatCubit({required this.api, required this.realtime})
    : super(const GlobalChatState()) {
    _messageSubscription = realtime.chatMessageUpdates.listen(_onCreated);
    _deletedSubscription = realtime.chatMessageDeletedUpdates.listen(
      _onDeleted,
    );
    _bannedSubscription = realtime.chatUserBannedUpdates.listen(_onBanned);
  }

  final ChatApiService api;
  final RealtimeService realtime;
  late final StreamSubscription<ChatMessageUpdate> _messageSubscription;
  late final StreamSubscription<ChatMessageDeletedUpdate> _deletedSubscription;
  late final StreamSubscription<ChatUserBannedUpdate> _bannedSubscription;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final page = await api.getGlobalMessages();
      final mute = await api.getGlobalMute();
      emit(
        state.copyWith(
          messages: page.items.reversed.toList(),
          isLoading: false,
          isMuted: mute.isMuted,
        ),
      );
      await realtime.joinGlobalChat();
    } catch (_) {
      emit(
        state.copyWith(isLoading: false, error: 'تعذر تحميل المحادثة العامة'),
      );
    }
  }

  Future<void> toggleMute() async {
    if (state.isMuted) {
      await api.clearGlobalMute();
      emit(state.copyWith(isMuted: false));
    } else {
      final mute = await api.setGlobalMute();
      emit(state.copyWith(isMuted: mute.isMuted));
    }
  }

  Future<void> send(String body) async {
    final text = body.trim();
    if (text.isEmpty || state.isSending) return;
    emit(state.copyWith(isSending: true, clearError: true));
    try {
      final message = await api.sendGlobalMessage(
        SendChatMessageRequest(body: text),
      );
      _onCreated(
        ChatMessageUpdate(
          id: message.id,
          roomId: message.roomId,
          senderUserId: message.senderUserId,
          body: message.body,
          createdAtUtc: message.createdAtUtc,
          isGlobal: true,
          replyToMessageId: message.replyToMessageId,
          mentions: message.mentions
              .map((mention) => ChatMentionUpdate(
                    targetId: mention.targetId,
                    type: mention.type,
                  ))
              .toList(growable: false),
        ),
      );
      emit(state.copyWith(isSending: false));
    } catch (_) {
      emit(state.copyWith(isSending: false, error: 'تعذر إرسال الرسالة'));
    }
  }

  void _onCreated(ChatMessageUpdate update) {
    if (!update.isGlobal || state.messages.any((message) => message.id == update.id)) {
      return;
    }
    emit(
      state.copyWith(
        messages: [
          ...state.messages,
          ChatMessageModel(
            id: update.id,
            roomId: update.roomId,
            senderUserId: update.senderUserId,
            body: update.body,
            createdAtUtc: update.createdAtUtc,
            isDeleted: false,
            replyToMessageId: update.replyToMessageId,
            mentions: update.mentions
                .map((mention) => ChatMentionModel(
                      targetId: mention.targetId,
                      type: mention.type,
                    ))
                .toList(growable: false),
          ),
        ],
      ),
    );
  }

  void _onDeleted(ChatMessageDeletedUpdate update) {
    final messages = state.messages
        .where((message) => message.id != update.messageId)
        .toList();
    if (messages.length != state.messages.length) {
      emit(state.copyWith(messages: messages));
    }
  }

  void _onBanned(ChatUserBannedUpdate update) {
    if (update.roomId == null) {
      emit(state.copyWith(error: 'تم إيقافك عن استخدام المحادثة'));
    }
  }

  @override
  Future<void> close() async {
    await _messageSubscription.cancel();
    await _deletedSubscription.cancel();
    await _bannedSubscription.cancel();
    return super.close();
  }
}

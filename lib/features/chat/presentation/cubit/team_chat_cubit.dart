import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/realtime_service.dart';
import '../../data/apis/chat_api_service.dart';
import '../../data/models/chat_message_model.dart';
import '../../data/models/chat_message_page_model.dart';
import '../../data/models/send_chat_message_request.dart';
import '../../../teams/data/apis/teams_api_service.dart';
import '../../../teams/data/models/team_member_model.dart';
import '../../../teams/data/models/team_profile_model.dart';

class TeamChatState {
  const TeamChatState({
    this.messages = const [],
    this.isLoading = false,
    this.isSending = false,
    this.isMuted = false,
    this.isLoadingMore = false,
    this.hasMore = false,
    this.replyTo,
    this.typingUserName,
    this.teamName,
    this.members = const [],
    this.error,
  });

  final List<ChatMessageModel> messages;
  final bool isLoading;
  final bool isSending;
  final bool isMuted;
  final bool isLoadingMore;
  final bool hasMore;
  final ChatMessageModel? replyTo;
  final String? typingUserName;
  final String? teamName;
  final List<TeamMemberModel> members;
  final String? error;

  TeamChatState copyWith({
    List<ChatMessageModel>? messages,
    bool? isLoading,
    bool? isSending,
    bool? isMuted,
    bool? isLoadingMore,
    bool? hasMore,
    ChatMessageModel? replyTo,
    bool clearReply = false,
    String? typingUserName,
    bool clearTypingUser = false,
    String? teamName,
    List<TeamMemberModel>? members,
    String? error,
    bool clearError = false,
  }) => TeamChatState(
    messages: messages ?? this.messages,
    isLoading: isLoading ?? this.isLoading,
    isSending: isSending ?? this.isSending,
    isMuted: isMuted ?? this.isMuted,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    hasMore: hasMore ?? this.hasMore,
    replyTo: clearReply ? null : replyTo ?? this.replyTo,
    typingUserName: clearTypingUser
        ? null
        : typingUserName ?? this.typingUserName,
    teamName: teamName ?? this.teamName,
    members: members ?? this.members,
    error: clearError ? null : error ?? this.error,
  );
}

class TeamChatCubit extends Cubit<TeamChatState> {
  TeamChatCubit({
    required this.api,
    required this.realtime,
    required this.teamsApi,
  }) : super(const TeamChatState()) {
    _messageSubscription = realtime.chatMessageUpdates.listen(_onCreated);
    _deletedSubscription = realtime.chatMessageDeletedUpdates.listen(
      _onDeleted,
    );
    _bannedSubscription = realtime.chatUserBannedUpdates.listen(_onBanned);
    _reactionSubscription = realtime.chatReactionUpdates.listen(_onReaction);
    _typingSubscription = realtime.chatTypingUpdates.listen(_onTyping);
  }

  final ChatApiService api;
  final RealtimeService realtime;
  final TeamsApiService teamsApi;
  late final StreamSubscription<ChatMessageUpdate> _messageSubscription;
  late final StreamSubscription<ChatMessageDeletedUpdate> _deletedSubscription;
  late final StreamSubscription<ChatUserBannedUpdate> _bannedSubscription;
  late final StreamSubscription<ChatReactionUpdate> _reactionSubscription;
  late final StreamSubscription<ChatTypingUpdate> _typingSubscription;
  String? _teamId;
  DateTime? _nextBeforeUtc;
  String? _nextBeforeId;

  Future<void> load(String teamId) async {
    _teamId = teamId;
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final results = await Future.wait([
        api.getTeamMessages(teamId, pageSize: 20),
        api.getTeamMute(teamId),
        teamsApi.getTeamProfile(teamId),
      ]);
      final page = results[0] as ChatMessagePageModel;
      final mute = results[1] as ChatMuteModel;
      final profile = results[2] as TeamProfileModel;
      emit(
        state.copyWith(
          messages: page.items.reversed.toList(),
          isLoading: false,
          isMuted: mute.isMuted,
          teamName: profile.name,
          members: profile.roster,
          hasMore: page.nextBeforeUtc != null && page.nextBeforeId != null,
        ),
      );
      _nextBeforeUtc = page.nextBeforeUtc;
      _nextBeforeId = page.nextBeforeId;
      await api.markTeamRead(teamId);
      await realtime.joinTeamChat(teamId);
    } catch (_) {
      emit(state.copyWith(isLoading: false, error: 'تعذر تحميل رسائل الفريق'));
    }
  }

  Future<void> loadOlder() async {
    final teamId = _teamId;
    if (teamId == null ||
        state.isLoadingMore ||
        !state.hasMore ||
        _nextBeforeUtc == null ||
        _nextBeforeId == null) {
      return;
    }
    emit(state.copyWith(isLoadingMore: true));
    try {
      final page = await api.getTeamMessages(
        teamId,
        beforeUtc: _nextBeforeUtc!.toIso8601String(),
        beforeId: _nextBeforeId,
        pageSize: 20,
      );
      final older = page.items.reversed.toList();
      emit(
        state.copyWith(
          messages: [...older, ...state.messages],
          isLoadingMore: false,
          hasMore: page.nextBeforeUtc != null && page.nextBeforeId != null,
        ),
      );
      _nextBeforeUtc = page.nextBeforeUtc;
      _nextBeforeId = page.nextBeforeId;
    } catch (_) {
      emit(state.copyWith(isLoadingMore: false));
    }
  }

  Future<void> send(
    String body, {
    List<String> mentionedUserIds = const [],
    List<String> mentionedTeamIds = const [],
  }) async {
    final teamId = _teamId;
    final text = body.trim();
    if (teamId == null || text.isEmpty || state.isSending) return;
    emit(state.copyWith(isSending: true, clearError: true));
    try {
      final message = await api.sendTeamMessage(
        teamId,
        SendChatMessageRequest(
          body: text,
          replyToMessageId: state.replyTo?.id,
          mentionedUserIds: mentionedUserIds,
          mentionedTeamIds: mentionedTeamIds,
        ),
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
          isGlobal: false,
          teamId: teamId,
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
      emit(state.copyWith(isSending: false, clearReply: true));
    } catch (_) {
      emit(state.copyWith(isSending: false, error: 'تعذر إرسال الرسالة'));
    }
  }

  Future<void> toggleMute() async {
    final teamId = _teamId;
    if (teamId == null) return;
    if (state.isMuted) {
      await api.clearTeamMute(teamId);
      emit(state.copyWith(isMuted: false));
    } else {
      final mute = await api.setTeamMute(teamId);
      emit(state.copyWith(isMuted: mute.isMuted));
    }
  }

  void replyTo(ChatMessageModel message) =>
      emit(state.copyWith(replyTo: message));
  void clearReply() => emit(state.copyWith(clearReply: true));

  Future<void> toggleReaction(ChatMessageModel message, String reaction) async {
    final current = message.reactions
        .where((item) => item.reactedByMe)
        .firstOrNull;
    final result = current?.reaction == reaction
        ? await api.clearReaction(message.id)
        : await api.setReaction(message.id, reaction);
    _replaceReactions(message.id, result.items);
  }

  void setTyping(bool value) => realtime.sendTeamTyping(_teamId ?? '', value);

  void _replaceReactions(String messageId, List<ChatReactionModel> reactions) {
    emit(
      state.copyWith(
        messages: [
          for (final message in state.messages)
            if (message.id == messageId)
              message.copyWithReactions(reactions)
            else
              message,
        ],
      ),
    );
  }

  void _onReaction(ChatReactionUpdate update) {
    if (!update.isGlobal && update.teamId == _teamId) {
      _replaceReactions(update.messageId, [
        for (final item in update.items)
          ChatReactionModel(
            reaction: item.reaction,
            count: item.count,
            reactedByMe: item.reactedByMe,
          ),
      ]);
    }
  }

  void _onTyping(ChatTypingUpdate update) {
    if (!update.isGlobal && update.teamId == _teamId) {
      emit(
        state.copyWith(
          typingUserName: update.isTyping ? update.displayName : null,
          clearTypingUser: !update.isTyping,
        ),
      );
    }
  }

  void _onCreated(ChatMessageUpdate update) {
    if (_teamId == null ||
        update.isGlobal ||
        update.teamId != _teamId ||
        state.messages.any((message) => message.id == update.id)) {
      return;
    }
    final message = ChatMessageModel(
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
    );
    emit(state.copyWith(messages: [...state.messages, message]));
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
    if (update.roomId == null ||
        state.messages.any((message) => message.roomId == update.roomId)) {
      emit(state.copyWith(error: 'تم إيقافك عن استخدام المحادثة'));
    } else {
      return;
    }
  }

  @override
  Future<void> close() async {
    final teamId = _teamId;
    if (teamId != null) await realtime.leaveTeamChat(teamId);
    await _messageSubscription.cancel();
    await _deletedSubscription.cancel();
    await _bannedSubscription.cancel();
    await _reactionSubscription.cancel();
    await _typingSubscription.cancel();
    return super.close();
  }
}

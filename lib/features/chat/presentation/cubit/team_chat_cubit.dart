import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/realtime_service.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../data/apis/chat_api_service.dart';
import '../../data/models/chat_message_model.dart';
import '../../data/models/chat_message_page_model.dart';
import '../../data/models/report_chat_message_request.dart';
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
    this.isGlobalMuted = false,
    this.isLoadingMore = false,
    this.hasMore = false,
    this.replyTo,
    this.typingUserName,
    this.teamName,
    this.otherTeamOnline = false,
    this.members = const [],
    this.error,
  });

  final List<ChatMessageModel> messages;
  final bool isLoading;
  final bool isSending;
  final bool isMuted;
  final bool isGlobalMuted;
  final bool isLoadingMore;
  final bool hasMore;
  final ChatMessageModel? replyTo;
  final String? typingUserName;
  final String? teamName;
  final bool otherTeamOnline;
  final List<TeamMemberModel> members;
  final String? error;

  TeamChatState copyWith({
    List<ChatMessageModel>? messages,
    bool? isLoading,
    bool? isSending,
    bool? isMuted,
    bool? isGlobalMuted,
    bool? isLoadingMore,
    bool? hasMore,
    ChatMessageModel? replyTo,
    bool clearReply = false,
    String? typingUserName,
    bool clearTypingUser = false,
    String? teamName,
    bool? otherTeamOnline,
    List<TeamMemberModel>? members,
    String? error,
    bool clearError = false,
  }) => TeamChatState(
    messages: messages ?? this.messages,
    isLoading: isLoading ?? this.isLoading,
    isSending: isSending ?? this.isSending,
    isMuted: isMuted ?? this.isMuted,
    isGlobalMuted: isGlobalMuted ?? this.isGlobalMuted,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    hasMore: hasMore ?? this.hasMore,
    replyTo: clearReply ? null : replyTo ?? this.replyTo,
    typingUserName: clearTypingUser
        ? null
        : typingUserName ?? this.typingUserName,
    teamName: teamName ?? this.teamName,
    otherTeamOnline: otherTeamOnline ?? this.otherTeamOnline,
    members: members ?? this.members,
    error: clearError ? null : error ?? this.error,
  );
}

class TeamChatCubit extends Cubit<TeamChatState>
    with SafeEmitCubitMixin<TeamChatState> {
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
    _presenceSubscription = realtime.chatPresenceUpdates.listen(_onPresence);
    _readSubscription = realtime.chatRoomReadUpdates.listen(_onRoomRead);
  }

  final ChatApiService api;
  final RealtimeService realtime;
  final TeamsApiService teamsApi;
  late final StreamSubscription<ChatMessageUpdate> _messageSubscription;
  late final StreamSubscription<ChatMessageDeletedUpdate> _deletedSubscription;
  late final StreamSubscription<ChatUserBannedUpdate> _bannedSubscription;
  late final StreamSubscription<ChatReactionUpdate> _reactionSubscription;
  late final StreamSubscription<ChatTypingUpdate> _typingSubscription;
  late final StreamSubscription<ChatPresenceUpdate> _presenceSubscription;
  late final StreamSubscription<ChatRoomReadUpdate> _readSubscription;
  final Map<String, DateTime> _liveReaders = {};
  String? _teamId;
  String? _otherTeamId;
  String? _roomId;
  bool _isDirect = false;
  DateTime? _nextBeforeUtc;
  String? _nextBeforeId;

  Future<void> load(String teamId) async {
    _teamId = teamId;
    _otherTeamId = null;
    _roomId = null;
    _isDirect = false;
    _nextBeforeUtc = null;
    _nextBeforeId = null;
    emitIfOpen(
      state.copyWith(
        messages: const [],
        isLoading: true,
        isGlobalMuted: false,
        hasMore: false,
        clearError: true,
        otherTeamOnline: false,
      ),
    );
    try {
      final results = await Future.wait([
        api.getTeamMessages(teamId, pageSize: 20),
        api.getTeamMute(teamId),
        api.getGlobalMute(),
        teamsApi.getTeamProfile(teamId),
      ]);
      final page = results[0] as ChatMessagePageModel;
      final mute = results[1] as ChatMuteModel;
      final globalMute = results[2] as ChatMuteModel;
      final profile = results[3] as TeamProfileModel;
      emitIfOpen(
        state.copyWith(
          messages: page.items.reversed.toList(),
          isLoading: false,
          isMuted: mute.isMuted,
          isGlobalMuted: globalMute.isMuted,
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
      emitIfOpen(
        state.copyWith(isLoading: false, error: 'chat.errors.load_team'),
      );
    }
  }

  Future<void> loadDirect(String teamId, String otherTeamId) async {
    _teamId = teamId;
    _otherTeamId = otherTeamId;
    _roomId = null;
    _isDirect = true;
    _nextBeforeUtc = null;
    _nextBeforeId = null;
    emitIfOpen(
      state.copyWith(
        messages: const [],
        isLoading: true,
        hasMore: false,
        clearError: true,
        otherTeamOnline: false,
      ),
    );
    try {
      final room = await api.getTeamDirectRoom(teamId, otherTeamId);
      final page = await api.getTeamDirectMessages(
        teamId,
        otherTeamId,
        pageSize: 20,
      );
      _roomId = room.roomId;
      emitIfOpen(
        state.copyWith(
          messages: page.items.reversed.toList(),
          isLoading: false,
          isMuted: false,
          teamName: room.otherTeamName,
          members: const [],
          hasMore: page.nextBeforeUtc != null && page.nextBeforeId != null,
        ),
      );
      _nextBeforeUtc = page.nextBeforeUtc;
      _nextBeforeId = page.nextBeforeId;
      await api.markTeamDirectRead(teamId, otherTeamId);
      await realtime.joinTeamDirectChat(teamId, otherTeamId);
    } catch (_) {
      emitIfOpen(
        state.copyWith(isLoading: false, error: 'chat.errors.load_direct'),
      );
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
    emitIfOpen(state.copyWith(isLoadingMore: true));
    try {
      final page = _isDirect
          ? await api.getTeamDirectMessages(
              teamId,
              _otherTeamId!,
              beforeUtc: _nextBeforeUtc!.toIso8601String(),
              beforeId: _nextBeforeId,
              pageSize: 20,
            )
          : await api.getTeamMessages(
              teamId,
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

  Future<void> send(
    String body, {
    List<String> mentionedUserIds = const [],
    List<String> mentionedTeamIds = const [],
  }) async {
    final teamId = _teamId;
    final text = body.trim();
    if (teamId == null || text.isEmpty || state.isSending) return;
    emitIfOpen(state.copyWith(isSending: true, clearError: true));
    try {
      final request = SendChatMessageRequest(
        body: text,
        replyToMessageId: state.replyTo?.id,
        mentionedUserIds: mentionedUserIds,
        mentionedTeamIds: mentionedTeamIds,
      );
      final message = _isDirect
          ? await api.sendTeamDirectMessage(teamId, _otherTeamId!, request)
          : await api.sendTeamMessage(teamId, request);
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
      emitIfOpen(state.copyWith(isSending: false, clearReply: true));
    } catch (_) {
      emitIfOpen(state.copyWith(isSending: false, error: 'chat.errors.send'));
    }
  }

  Future<void> toggleMute() async {
    final teamId = _teamId;
    if (teamId == null || _isDirect) return;
    if (state.isMuted) {
      await api.clearTeamMute(teamId);
      emitIfOpen(state.copyWith(isMuted: false));
    } else {
      final mute = await api.setTeamMute(teamId);
      emitIfOpen(state.copyWith(isMuted: mute.isMuted));
    }
  }

  Future<void> toggleGlobalMute() async {
    if (state.isGlobalMuted) {
      await api.clearGlobalMute();
      emitIfOpen(state.copyWith(isGlobalMuted: false));
    } else {
      final mute = await api.setGlobalMute();
      emitIfOpen(state.copyWith(isGlobalMuted: mute.isMuted));
    }
  }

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

  Future<void> toggleReaction(ChatMessageModel message, String reaction) async {
    final current = message.reactions
        .where((item) => item.reactedByMe)
        .firstOrNull;
    final result = current?.reaction == reaction
        ? await api.clearReaction(message.id)
        : await api.setReaction(message.id, reaction);
    _replaceReactions(message.id, result.items);
  }

  void setTyping(bool value) {
    final teamId = _teamId;
    if (teamId == null) return;
    if (_isDirect) {
      realtime.sendTeamDirectTyping(teamId, _otherTeamId!, value);
    } else {
      realtime.sendTeamTyping(teamId, value);
    }
  }

  void _replaceReactions(String messageId, List<ChatReactionModel> reactions) {
    emitIfOpen(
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
    if (!update.isGlobal &&
        ((_isDirect && update.roomId == _roomId) ||
            (!_isDirect && update.teamId == _teamId))) {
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
    if (!update.isGlobal &&
        ((_isDirect && update.roomId == _roomId) ||
            (!_isDirect && update.teamId == _teamId))) {
      emitIfOpen(
        state.copyWith(
          typingUserName: update.isTyping ? update.displayName : null,
          clearTypingUser: !update.isTyping,
        ),
      );
    }
  }

  void _onPresence(ChatPresenceUpdate update) {
    if (!_isDirect ||
        update.roomId != _roomId ||
        update.teamId != _otherTeamId) {
      return;
    }
    emitIfOpen(state.copyWith(otherTeamOnline: update.isOnline));
  }

  void _onCreated(ChatMessageUpdate update) {
    if (_teamId == null ||
        update.isGlobal ||
        (_isDirect ? update.roomId != _roomId : update.teamId != _teamId) ||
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
    emitIfOpen(state.copyWith(messages: [...state.messages, message]));
    if (!update.isMine) {
      if (_isDirect && _otherTeamId != null) {
        unawaited(
          api.markTeamDirectRead(_teamId!, _otherTeamId!).catchError((_) {}),
        );
      } else {
        unawaited(api.markTeamRead(_teamId!).catchError((_) {}));
      }
    }
  }

  void _onRoomRead(ChatRoomReadUpdate update) {
    if (update.isGlobal) return;
    final matchesRoom = _isDirect
        ? update.roomId == _roomId
        : update.teamId == _teamId;
    if (!matchesRoom) return;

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
        .where(
          (message) =>
              message.id != update.messageId || message.roomId != update.roomId,
        )
        .toList();
    if (messages.length != state.messages.length) {
      emitIfOpen(state.copyWith(messages: messages));
    }
  }

  void _onBanned(ChatUserBannedUpdate update) {
    if (update.roomId == null ||
        state.messages.any((message) => message.roomId == update.roomId)) {
      emitIfOpen(state.copyWith(error: 'chat.errors.banned'));
    } else {
      return;
    }
  }

  @override
  Future<void> close() async {
    final teamId = _teamId;
    if (teamId != null) {
      if (_isDirect) {
        await realtime.leaveTeamDirectChat(teamId, _otherTeamId!);
      } else {
        await realtime.leaveTeamChat(teamId);
      }
    }
    await _messageSubscription.cancel();
    await _deletedSubscription.cancel();
    await _bannedSubscription.cancel();
    await _reactionSubscription.cancel();
    await _typingSubscription.cancel();
    await _presenceSubscription.cancel();
    await _readSubscription.cancel();
    return super.close();
  }
}

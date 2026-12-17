// The query map needs conditional key/value pairs for nullable cursors.
// ignore_for_file: use_null_aware_elements

import 'package:dio/dio.dart';

import '../../../../core/network/api_constants.dart';
import '../models/chat_direct_room_model.dart';
import '../models/chat_message_model.dart';
import '../models/chat_message_page_model.dart';
import '../models/report_chat_message_request.dart';
import '../models/send_chat_message_request.dart';

class ChatApiService {
  ChatApiService(this._dio);

  final Dio _dio;

  Future<ChatMessagePageModel> getGlobalMessages({
    String? beforeUtc,
    String? beforeId,
    int pageSize = 50,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.globalChatMessages,
      queryParameters: {
        if (beforeUtc case final value?) 'beforeUtc': value,
        if (beforeId case final value?) 'beforeId': value,
        'pageSize': pageSize,
      },
    );
    return ChatMessagePageModel.fromJson(response.data!);
  }

  Future<ChatMessageModel> sendGlobalMessage(
    SendChatMessageRequest body,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.globalChatMessages,
      data: body.toJson(),
    );
    return ChatMessageModel.fromJson(response.data!);
  }

  Future<ChatMessagePageModel> getTeamMessages(
    String teamId, {
    String? beforeUtc,
    String? beforeId,
    int pageSize = 50,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.teamChatMessages.replaceFirst('{id}', teamId),
      queryParameters: {
        if (beforeUtc case final value?) 'beforeUtc': value,
        if (beforeId case final value?) 'beforeId': value,
        'pageSize': pageSize,
      },
    );
    return ChatMessagePageModel.fromJson(response.data!);
  }

  Future<ChatMessageModel> sendTeamMessage(
    String teamId,
    SendChatMessageRequest body,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.teamChatMessages.replaceFirst('{id}', teamId),
      data: body.toJson(),
    );
    return ChatMessageModel.fromJson(response.data!);
  }

  Future<void> reportMessage(
    String messageId,
    ReportChatMessageRequest body,
  ) async {
    await _dio.post<void>(
      ApiConstants.reportChatMessage.replaceFirst('{messageId}', messageId),
      data: body.toJson(),
    );
  }

  Future<ChatMuteModel> getTeamMute(String teamId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.teamChatMute.replaceFirst('{id}', teamId),
    );
    return ChatMuteModel.fromJson(response.data!);
  }

  Future<ChatMuteModel> getGlobalMute() async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.globalChatMute,
    );
    return ChatMuteModel.fromJson(response.data!);
  }

  Future<ChatMuteModel> setGlobalMute() async {
    final response = await _dio.put<Map<String, dynamic>>(
      ApiConstants.globalChatMute,
      data: const {'mutedUntilUtc': null},
    );
    return ChatMuteModel.fromJson(response.data!);
  }

  Future<void> clearGlobalMute() async {
    await _dio.delete<void>(ApiConstants.globalChatMute);
  }

  Future<ChatMuteModel> setTeamMute(
    String teamId, {
    DateTime? mutedUntilUtc,
  }) async {
    final response = await _dio.put<Map<String, dynamic>>(
      ApiConstants.teamChatMute.replaceFirst('{id}', teamId),
      data: {'mutedUntilUtc': mutedUntilUtc?.toUtc().toIso8601String()},
    );
    return ChatMuteModel.fromJson(response.data!);
  }

  Future<void> clearTeamMute(String teamId) async {
    await _dio.delete<void>(
      ApiConstants.teamChatMute.replaceFirst('{id}', teamId),
    );
  }

  Future<ChatMessageReactionsModel> setReaction(
    String messageId,
    String reaction,
  ) async {
    final response = await _dio.put<Map<String, dynamic>>(
      ApiConstants.chatMessageReaction.replaceFirst('{messageId}', messageId),
      data: {'reaction': reaction},
    );
    return ChatMessageReactionsModel.fromJson(response.data!);
  }

  Future<ChatMessageReactionsModel> clearReaction(String messageId) async {
    final response = await _dio.delete<Map<String, dynamic>>(
      ApiConstants.chatMessageReaction.replaceFirst('{messageId}', messageId),
    );
    return ChatMessageReactionsModel.fromJson(response.data!);
  }

  Future<void> markGlobalRead() async {
    await _dio.post<void>(ApiConstants.globalChatRead);
  }

  Future<ChatMessageReadersModel> getMessageReaders(String messageId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.chatMessageReaders.replaceFirst('{messageId}', messageId),
    );
    return ChatMessageReadersModel.fromJson(response.data!);
  }

  Future<void> markTeamRead(String teamId) async {
    await _dio.post<void>(
      ApiConstants.teamChatRead.replaceFirst('{id}', teamId),
    );
  }

  Future<ChatDirectRoomModel> getTeamDirectRoom(
    String teamId,
    String otherTeamId,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.teamDirectChat
          .replaceFirst('{id}', teamId)
          .replaceFirst('{otherTeamId}', otherTeamId),
    );
    return ChatDirectRoomModel.fromJson(response.data!);
  }

  Future<ChatMessagePageModel> getTeamDirectMessages(
    String teamId,
    String otherTeamId, {
    String? beforeUtc,
    String? beforeId,
    int pageSize = 20,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.teamDirectChatMessages
          .replaceFirst('{id}', teamId)
          .replaceFirst('{otherTeamId}', otherTeamId),
      queryParameters: {
        if (beforeUtc case final value?) 'beforeUtc': value,
        if (beforeId case final value?) 'beforeId': value,
        'pageSize': pageSize,
      },
    );
    return ChatMessagePageModel.fromJson(response.data!);
  }

  Future<ChatMessageModel> sendTeamDirectMessage(
    String teamId,
    String otherTeamId,
    SendChatMessageRequest body,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.teamDirectChatMessages
          .replaceFirst('{id}', teamId)
          .replaceFirst('{otherTeamId}', otherTeamId),
      data: body.toJson(),
    );
    return ChatMessageModel.fromJson(response.data!);
  }

  Future<void> markTeamDirectRead(String teamId, String otherTeamId) async {
    await _dio.post<void>(
      ApiConstants.teamDirectChatRead
          .replaceFirst('{id}', teamId)
          .replaceFirst('{otherTeamId}', otherTeamId),
    );
  }

  Future<ChatUnreadSummaryModel> getUnreadSummary() async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.chatUnreadSummary,
    );
    return ChatUnreadSummaryModel.fromJson(response.data!);
  }
}

class ChatMuteModel {
  const ChatMuteModel({required this.isMuted, this.mutedUntilUtc});

  factory ChatMuteModel.fromJson(Map<String, dynamic> json) => ChatMuteModel(
    isMuted: json['isMuted'] as bool? ?? false,
    mutedUntilUtc: json['mutedUntilUtc'] is String
        ? DateTime.tryParse(json['mutedUntilUtc'] as String)?.toUtc()
        : null,
  );

  final bool isMuted;
  final DateTime? mutedUntilUtc;
}

class ChatMessageReactionsModel {
  const ChatMessageReactionsModel({
    required this.messageId,
    required this.items,
  });

  factory ChatMessageReactionsModel.fromJson(Map<String, dynamic> json) =>
      ChatMessageReactionsModel(
        messageId: json['messageId'] as String,
        items: (json['items'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(ChatReactionModel.fromJson)
            .toList(),
      );

  final String messageId;
  final List<ChatReactionModel> items;
}

class ChatUnreadRoomModel {
  const ChatUnreadRoomModel({
    required this.roomId,
    this.teamId,
    this.otherTeamId,
    required this.isGlobal,
    required this.unreadCount,
    required this.mentionCount,
  });

  factory ChatUnreadRoomModel.fromJson(Map<String, dynamic> json) =>
      ChatUnreadRoomModel(
        roomId: json['roomId'] as String,
        teamId: json['teamId'] as String?,
        otherTeamId: json['otherTeamId'] as String?,
        isGlobal: json['isGlobal'] as bool? ?? false,
        unreadCount: json['unreadCount'] as int? ?? 0,
        mentionCount: json['mentionCount'] as int? ?? 0,
      );

  final String roomId;
  final String? teamId;
  final String? otherTeamId;
  final bool isGlobal;
  final int unreadCount;
  final int mentionCount;
}

class ChatUnreadSummaryModel {
  const ChatUnreadSummaryModel({
    required this.totalUnread,
    required this.totalMentions,
    required this.rooms,
  });

  factory ChatUnreadSummaryModel.fromJson(Map<String, dynamic> json) =>
      ChatUnreadSummaryModel(
        totalUnread: json['totalUnread'] as int? ?? 0,
        totalMentions: json['totalMentions'] as int? ?? 0,
        rooms: (json['rooms'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(ChatUnreadRoomModel.fromJson)
            .toList(),
      );

  final int totalUnread;
  final int totalMentions;
  final List<ChatUnreadRoomModel> rooms;
}

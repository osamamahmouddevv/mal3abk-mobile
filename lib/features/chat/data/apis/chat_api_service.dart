// The query map needs conditional key/value pairs for nullable cursors.
// ignore_for_file: use_null_aware_elements

import 'package:dio/dio.dart';

import '../../../../core/network/api_constants.dart';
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
    final response = await _dio.get<Map<String, dynamic>>(ApiConstants.globalChatMute);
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

  Future<ChatMuteModel> setTeamMute(String teamId, {DateTime? mutedUntilUtc}) async {
    final response = await _dio.put<Map<String, dynamic>>(
      ApiConstants.teamChatMute.replaceFirst('{id}', teamId),
      data: {'mutedUntilUtc': mutedUntilUtc?.toUtc().toIso8601String()},
    );
    return ChatMuteModel.fromJson(response.data!);
  }

  Future<void> clearTeamMute(String teamId) async {
    await _dio.delete<void>(ApiConstants.teamChatMute.replaceFirst('{id}', teamId));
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

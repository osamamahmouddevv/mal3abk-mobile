import 'package:dio/dio.dart';

import '../../../../core/network/api_constants.dart';
import '../models/support_ticket_model.dart';

class SupportApiService {
  SupportApiService(this._dio);

  final Dio _dio;

  Future<SupportTicketPageModel> listTickets({
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.supportTickets,
      queryParameters: {'page': page, 'pageSize': pageSize},
    );
    return SupportTicketPageModel.fromJson(response.data!);
  }

  Future<SupportTicketDetailModel> openTicket({
    required String category,
    required String subject,
    required String message,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.supportTickets,
      data: {'category': category, 'subject': subject, 'message': message},
    );
    return SupportTicketDetailModel.fromJson(response.data!);
  }

  Future<SupportTicketDetailModel> getTicket(String ticketId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.supportTicket.replaceFirst('{id}', ticketId),
    );
    return SupportTicketDetailModel.fromJson(response.data!);
  }

  Future<SupportTicketDetailModel> reply(
    String ticketId,
    String message,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.supportTicketMessages.replaceFirst('{id}', ticketId),
      data: {'message': message},
    );
    return SupportTicketDetailModel.fromJson(response.data!);
  }
}

import '../../../../core/network/api_result.dart';
import '../../data/models/support_ticket_model.dart';

abstract class SupportRepo {
  Future<ApiResult<SupportTicketPageModel>> listTickets({int page = 1});

  Future<ApiResult<SupportTicketDetailModel>> openTicket({
    required String category,
    required String subject,
    required String message,
  });

  Future<ApiResult<SupportTicketDetailModel>> getTicket(String ticketId);

  Future<ApiResult<SupportTicketDetailModel>> reply(
    String ticketId,
    String message,
  );
}

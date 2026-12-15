import '../../../../core/network/api_failure_mapper.dart';
import '../../../../core/network/api_result.dart';
import '../../domain/repos/support_repo.dart';
import '../apis/support_api_service.dart';
import '../models/support_ticket_model.dart';

class SupportRepoImpl implements SupportRepo {
  SupportRepoImpl({required this.api});

  final SupportApiService api;

  Future<ApiResult<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return ApiResult.success(await call());
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<SupportTicketPageModel>> listTickets({int page = 1}) =>
      _guard(() => api.listTickets(page: page));

  @override
  Future<ApiResult<SupportTicketDetailModel>> openTicket({
    required String category,
    required String subject,
    required String message,
  }) => _guard(
    () =>
        api.openTicket(category: category, subject: subject, message: message),
  );

  @override
  Future<ApiResult<SupportTicketDetailModel>> getTicket(String ticketId) =>
      _guard(() => api.getTicket(ticketId));

  @override
  Future<ApiResult<SupportTicketDetailModel>> reply(
    String ticketId,
    String message,
  ) => _guard(() => api.reply(ticketId, message));
}

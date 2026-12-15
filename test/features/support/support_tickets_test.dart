import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/network/api_result.dart';
import 'package:mal3abk/features/support/data/models/support_ticket_model.dart';
import 'package:mal3abk/features/support/domain/repos/support_repo.dart';
import 'package:mal3abk/features/support/presentation/cubit/support_tickets_cubit.dart';

void main() {
  final createdAt = DateTime.utc(2026, 12, 13, 10);

  SupportTicketSummaryModel summary({String id = 'ticket-1'}) =>
      SupportTicketSummaryModel(
        id: id,
        number: 'SUP-0001',
        category: 'Booking',
        priority: 'Normal',
        status: 'Open',
        subject: 'Booking issue',
        createdAtUtc: createdAt,
        lastActivityAtUtc: createdAt,
      );

  SupportTicketDetailModel detail() => SupportTicketDetailModel(
    ticket: summary(),
    messages: [
      SupportTicketMessageModel(
        id: 'message-1',
        authorKind: 'Requester',
        body: 'Hello',
        isInternal: false,
        createdAtUtc: createdAt,
      ),
    ],
  );

  test('ticket page reports whether another page exists', () {
    expect(
      const SupportTicketPageModel(
        items: [],
        page: 1,
        pageSize: 20,
        total: 21,
      ).hasMore,
      isTrue,
    );
    expect(
      const SupportTicketPageModel(
        items: [],
        page: 2,
        pageSize: 20,
        total: 21,
      ).hasMore,
      isFalse,
    );
  });

  test('opening and replying to a ticket updates the conversation', () async {
    final repo = _FakeSupportRepo(detail());
    final cubit = SupportTicketsCubit(repo: repo);
    addTearDown(cubit.close);

    final opened = await cubit.openTicket(
      category: 'Booking',
      subject: 'Booking issue',
      message: 'Hello',
    );
    expect(opened?.ticket.id, 'ticket-1');

    await cubit.reply('More details');
    expect(repo.lastReply, 'More details');
    expect(cubit.state.detail, isNotNull);
    expect(cubit.state.isSubmitting, isFalse);
  });
}

class _FakeSupportRepo implements SupportRepo {
  _FakeSupportRepo(this.value);

  final SupportTicketDetailModel value;
  String? lastReply;

  @override
  Future<ApiResult<SupportTicketPageModel>> listTickets({int page = 1}) async =>
      ApiResult.success(
        SupportTicketPageModel(
          items: [value.ticket],
          page: page,
          pageSize: 20,
          total: 1,
        ),
      );

  @override
  Future<ApiResult<SupportTicketDetailModel>> openTicket({
    required String category,
    required String subject,
    required String message,
  }) async => ApiResult.success(value);

  @override
  Future<ApiResult<SupportTicketDetailModel>> getTicket(
    String ticketId,
  ) async => ApiResult.success(value);

  @override
  Future<ApiResult<SupportTicketDetailModel>> reply(
    String ticketId,
    String message,
  ) async {
    lastReply = message;
    return ApiResult.success(value);
  }
}

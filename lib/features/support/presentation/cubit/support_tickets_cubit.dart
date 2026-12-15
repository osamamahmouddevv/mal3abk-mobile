import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_result.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../data/models/support_ticket_model.dart';
import '../../domain/repos/support_repo.dart';

class SupportTicketsState {
  const SupportTicketsState({
    this.items = const [],
    this.page = 1,
    this.hasMore = false,
    this.detail,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.isSubmitting = false,
    this.error,
  });

  final List<SupportTicketSummaryModel> items;
  final int page;
  final bool hasMore;
  final SupportTicketDetailModel? detail;
  final bool isLoading;
  final bool isLoadingMore;
  final bool isSubmitting;
  final String? error;

  SupportTicketsState copyWith({
    List<SupportTicketSummaryModel>? items,
    int? page,
    bool? hasMore,
    SupportTicketDetailModel? detail,
    bool clearDetail = false,
    bool? isLoading,
    bool? isLoadingMore,
    bool? isSubmitting,
    String? error,
    bool clearError = false,
  }) => SupportTicketsState(
    items: items ?? this.items,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    detail: clearDetail ? null : detail ?? this.detail,
    isLoading: isLoading ?? this.isLoading,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    error: clearError ? null : error ?? this.error,
  );
}

class SupportTicketsCubit extends Cubit<SupportTicketsState>
    with SafeEmitCubitMixin<SupportTicketsState> {
  SupportTicketsCubit({required this.repo})
    : super(const SupportTicketsState());

  final SupportRepo repo;

  Future<void> load() async {
    emitIfOpen(state.copyWith(isLoading: true, clearError: true));
    final result = await repo.listTickets();
    result.when(
      success: (page) => emitIfOpen(
        state.copyWith(
          items: page.items,
          page: page.page,
          hasMore: page.hasMore,
          isLoading: false,
        ),
      ),
      failure: (failure) =>
          emitIfOpen(state.copyWith(isLoading: false, error: failure.message)),
    );
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore) return;
    emitIfOpen(state.copyWith(isLoadingMore: true));
    final result = await repo.listTickets(page: state.page + 1);
    result.when(
      success: (page) => emitIfOpen(
        state.copyWith(
          items: [...state.items, ...page.items],
          page: page.page,
          hasMore: page.hasMore,
          isLoadingMore: false,
        ),
      ),
      failure: (_) => emitIfOpen(state.copyWith(isLoadingMore: false)),
    );
  }

  Future<void> loadDetail(String ticketId) async {
    emitIfOpen(
      state.copyWith(isLoading: true, clearError: true, clearDetail: true),
    );
    final result = await repo.getTicket(ticketId);
    result.when(
      success: (detail) =>
          emitIfOpen(state.copyWith(detail: detail, isLoading: false)),
      failure: (failure) =>
          emitIfOpen(state.copyWith(isLoading: false, error: failure.message)),
    );
  }

  Future<SupportTicketDetailModel?> openTicket({
    required String category,
    required String subject,
    required String message,
  }) async {
    emitIfOpen(state.copyWith(isSubmitting: true, clearError: true));
    final result = await repo.openTicket(
      category: category,
      subject: subject,
      message: message,
    );
    return result.when(
      success: (detail) {
        emitIfOpen(
          state.copyWith(
            detail: detail,
            isSubmitting: false,
            items: [detail.ticket, ...state.items],
          ),
        );
        return detail;
      },
      failure: (failure) {
        emitIfOpen(state.copyWith(isSubmitting: false, error: failure.message));
        return null;
      },
    );
  }

  Future<void> reply(String message) async {
    final detail = state.detail;
    if (detail == null || message.trim().isEmpty || state.isSubmitting) return;
    emitIfOpen(state.copyWith(isSubmitting: true, clearError: true));
    final result = await repo.reply(detail.ticket.id, message.trim());
    result.when(
      success: (updated) =>
          emitIfOpen(state.copyWith(detail: updated, isSubmitting: false)),
      failure: (failure) => emitIfOpen(
        state.copyWith(isSubmitting: false, error: failure.message),
      ),
    );
  }
}

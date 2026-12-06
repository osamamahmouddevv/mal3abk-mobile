import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/network/api_result.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../../venue_calendar/data/models/venue_customer_model.dart';
import '../../data/models/venue_customer_detail_model.dart';
import '../../domain/repos/venue_customers_repo.dart';

part 'venue_customers_cubit.freezed.dart';

enum VenueCustomersFilter { all, regular, noShow }

@freezed
abstract class VenueCustomersState with _$VenueCustomersState {
  const factory VenueCustomersState({
    @Default([]) List<VenueCustomerModel> items,
    @Default(0) int totalCount,
    @Default(1) int page,
    @Default('') String search,
    @Default(VenueCustomersFilter.all) VenueCustomersFilter filter,
    @Default(true) bool loading,
    String? error,
  }) = _VenueCustomersState;
}

extension VenueCustomersStateX on VenueCustomersState {
  /// The filter applies to the page shown, like the web page.
  List<VenueCustomerModel> get visible => [
    for (final c in items)
      if (filter == VenueCustomersFilter.all ||
          (filter == VenueCustomersFilter.regular && c.totalBookings >= 10) ||
          (filter == VenueCustomersFilter.noShow && c.noShows > 0))
        c,
  ];

  /// More customers on the server than loaded: scrolling near the end loads them.
  bool get hasMore => items.length < totalCount;
}

/// Customers who booked at this venue, only theirs.
class VenueCustomersCubit extends Cubit<VenueCustomersState>
    with SafeEmitCubitMixin<VenueCustomersState> {
  VenueCustomersCubit({
    required this.venueCustomersRepo,
    required this.venueId,
    this.debounce = const Duration(milliseconds: 300),
  }) : super(const VenueCustomersState());

  final VenueCustomersRepo venueCustomersRepo;
  final String venueId;
  final Duration debounce;

  /// Customers per page: 10, then the next 10 as the list is scrolled.
  static const int pageSize = 10;
  Timer? _timer;
  int _generation = 0;
  bool _loadingMore = false;

  /// The first page for the current search (a new search starts over).
  Future<void> load() async {
    final generation = ++_generation;
    _loadingMore = false;
    emitIfOpen(state.copyWith(loading: true, error: null, page: 1));
    final result = await venueCustomersRepo.getCustomers(
      venueId,
      search: state.search,
      page: 1,
      pageSize: pageSize,
    );
    if (generation != _generation) return;
    result.when(
      success: (p) => emitIfOpen(
        state.copyWith(
          items: p.items,
          totalCount: p.totalCount,
          loading: false,
        ),
      ),
      failure: (f) =>
          emitIfOpen(state.copyWith(loading: false, error: f.message)),
    );
  }

  /// The next page, appended. Ignored while one loads, when all are loaded,
  /// or if the search changed meanwhile; a failure keeps what is shown.
  Future<void> loadMore() async {
    if (_loadingMore || state.loading || !state.hasMore) return;
    _loadingMore = true;
    final generation = _generation;
    final next = state.page + 1;
    final result = await venueCustomersRepo.getCustomers(
      venueId,
      search: state.search,
      page: next,
      pageSize: pageSize,
    );
    _loadingMore = false;
    if (generation != _generation) return;
    result.when(
      success: (p) {
        final seen = state.items.map((c) => c.customerKey).toSet();
        emitIfOpen(
          state.copyWith(
            items: [
              ...state.items,
              ...p.items.where((c) => seen.add(c.customerKey)),
            ],
            // An empty page means the count moved: stop asking for more.
            totalCount: p.items.isEmpty ? state.items.length : p.totalCount,
            page: next,
          ),
        );
      },
      failure: (_) {},
    );
  }

  void setSearch(String text) {
    _timer?.cancel();
    _timer = Timer(debounce, () {
      emitIfOpen(state.copyWith(search: text.trim()));
      load();
    });
  }

  void setFilter(VenueCustomersFilter filter) =>
      emitIfOpen(state.copyWith(filter: filter));

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}

/// One customer's profile: numbers, last bookings and staff notes.
class VenueCustomerDetailCubit
    extends Cubit<ApiResult<VenueCustomerDetailModel>?>
    with SafeEmitCubitMixin<ApiResult<VenueCustomerDetailModel>?> {
  VenueCustomerDetailCubit({
    required this.venueCustomersRepo,
    required this.venueId,
    required this.customerKey,
  }) : super(null);

  final VenueCustomersRepo venueCustomersRepo;
  final String venueId;
  final String customerKey;

  Future<void> load() async =>
      emitIfOpen(await venueCustomersRepo.getCustomer(venueId, customerKey));

  /// Returns the failure key, or null once saved.
  Future<String?> addNote(String text) async {
    if (text.trim().isEmpty) return 'venue.customers.note_empty';
    final result = await venueCustomersRepo.addNote(venueId, customerKey, text);
    return result.when(
      success: (_) {
        load();
        return null;
      },
      failure: (f) => f.message,
    );
  }

  Future<String?> deleteNote(String noteId) async {
    final result = await venueCustomersRepo.deleteNote(
      venueId,
      customerKey,
      noteId,
    );
    return result.when(
      success: (_) {
        load();
        return null;
      },
      failure: (f) => f.message,
    );
  }
}

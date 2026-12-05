import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/location/location_service.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../data/models/explore_filter_model.dart';
import '../../data/models/explore_result_model.dart';
import '../../domain/use_cases/explore_venues_use_case.dart';
import 'explore_list_state.dart';

class ExploreListCubit extends Cubit<ExploreListState>
    with SafeEmitCubitMixin<ExploreListState> {
  ExploreListCubit({
    required this.exploreVenuesUseCase,
    required this.locationService,
  }) : super(const ExploreListState.initial());

  final ExploreVenuesUseCase exploreVenuesUseCase;
  final LocationService locationService;

  /// Venues per page: the list shows 10, then the next 10 as the player
  /// scrolls near its end.
  static const int pageSize = 10;

  bool _loadingMore = false;

  ExploreFilterModel filter = const ExploreFilterModel();

  int _requestId = 0;

  /// Where the player is, when they allowed it; enables "nearest first".
  GeoPoint? near;

  /// First load: uses the location only if it was already allowed, sorting
  /// nearest first, and never prompts.
  Future<void> start() async {
    near = await locationService.current();
    if (near != null) {
      filter = filter.copyWith(sort: ExploreSortOption.distance);
    }
    await fetchVenues();
  }

  /// "Near me": asks for the location if needed, then sorts nearest first.
  Future<bool> useMyLocation() async {
    final point = await locationService.current(ask: true);
    if (point == null) return false;
    near = point;
    await applyFilter(filter.copyWith(sort: ExploreSortOption.distance));
    return true;
  }

  /// "Near me" off: every area again, most popular first. The location is
  /// only used once more when the player turns it back on.
  Future<void> stopUsingLocation() {
    near = null;
    return applyFilter(
      filter.copyWith(
        sort: filter.sort == ExploreSortOption.distance
            ? ExploreSortOption.popularity
            : filter.sort,
        radiusKm: () => null,
      ),
    );
  }

  /// Takes one of the API's suggestions after an empty search.
  Future<void> applySuggestion(String code) =>
      applyFilter(filter.relaxedFor(code));

  /// A search asked for from another tab: its day and kick-off hour replace
  /// the current "when", and the other filters the player set are kept.
  Future<void> applyRequest(ExploreFilterModel request) => applyFilter(
    filter.copyWith(
      day: () => request.day,
      startHour: () => request.startHour,
      timeWindow: () => request.startHour == null ? request.timeWindow : null,
    ),
  );

  Future<void> applyFilter(ExploreFilterModel next) {
    filter = next;
    emitIfOpen(const ExploreListState.loading());
    return fetchVenues();
  }

  /// The first page for the current search (a new search starts over).
  Future<void> fetchVenues({String? city, String? area}) async {
    final requestId = ++_requestId;
    _loadingMore = false;
    if (state is! ExploreListSuccess) {
      emitIfOpen(const ExploreListState.loading());
    }
    final result = await exploreVenuesUseCase(
      near: near,
      city: city,
      area: area,
      filter: filter,
      page: 1,
      pageSize: pageSize,
    );
    if (requestId != _requestId) return;
    result.when(
      success: (data) => emitIfOpen(ExploreListState.success(data)),
      failure: (failure) => emitIfOpen(ExploreListState.error(failure.message)),
    );
  }

  /// The next page, appended to the list. Ignored while one is loading, when
  /// there is no more, or if the search changed meanwhile; a failure keeps
  /// what is shown so the player can scroll again to retry.
  Future<void> loadMore() async {
    final current = state;
    if (_loadingMore ||
        current is! ExploreListSuccess ||
        !current.result.hasMore) {
      return;
    }

    _loadingMore = true;
    final requestId = _requestId;
    final shown = current.result;
    final result = await exploreVenuesUseCase(
      near: near,
      filter: filter,
      page: shown.page + 1,
      pageSize: pageSize,
    );
    _loadingMore = false;
    if (requestId != _requestId) return;
    result.when(
      success: (next) {
        final seen = shown.items.map((v) => v.venueId).toSet();
        emitIfOpen(
          ExploreListState.success(
            ExploreResultModel(
              items: [
                ...shown.items,
                ...next.items.where((v) => seen.add(v.venueId)),
              ],
              page: next.page,
              pageSize: next.pageSize,
              totalCount: next.totalCount,
              hasMore: next.hasMore && next.items.isNotEmpty,
              suggestions: shown.suggestions,
            ),
          ),
        );
      },
      failure: (_) {},
    );
  }
}

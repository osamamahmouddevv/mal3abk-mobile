import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_result.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../data/models/team_challenge_model.dart';
import '../../domain/repos/matches_repo.dart';
import 'all_challenges_state.dart';

class AllChallengesCubit extends Cubit<AllChallengesState>
    with SafeEmitCubitMixin<AllChallengesState> {
  AllChallengesCubit({required this.matchesRepo})
    : super(const AllChallengesInitial());

  static const _pageSize = 20;

  final MatchesRepo matchesRepo;
  ChallengeStatus? _status;

  Future<void> load({ChallengeStatus? status}) async {
    _status = status;
    if (state is! AllChallengesSuccess) {
      emitIfOpen(const AllChallengesLoading());
    }

    final result = await matchesRepo.getAllChallenges(
      status: _status,
      pageSize: _pageSize,
    );
    result.when(
      success: (page) => emitIfOpen(
        AllChallengesSuccess(
          items: page.items,
          page: page.page,
          hasMore: page.hasMore,
        ),
      ),
      failure: (failure) => emitIfOpen(AllChallengesError(failure.message)),
    );
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! AllChallengesSuccess ||
        !current.hasMore ||
        current.isLoadingMore) {
      return;
    }

    emitIfOpen(current.copyWith(isLoadingMore: true));
    final result = await matchesRepo.getAllChallenges(
      status: _status,
      page: current.page + 1,
      pageSize: _pageSize,
    );
    result.when(
      success: (page) => emitIfOpen(
        current.copyWith(
          items: [...current.items, ...page.items],
          page: page.page,
          hasMore: page.hasMore,
          isLoadingMore: false,
        ),
      ),
      failure: (_) => emitIfOpen(current.copyWith(isLoadingMore: false)),
    );
  }
}

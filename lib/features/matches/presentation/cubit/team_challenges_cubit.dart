import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_result.dart';
import '../../../../core/utils/safe_emit_cubit_mixin.dart';
import '../../domain/repos/matches_repo.dart';
import 'team_challenges_state.dart';

class TeamChallengesCubit extends Cubit<TeamChallengesState>
    with SafeEmitCubitMixin<TeamChallengesState> {
  TeamChallengesCubit({required this.matchesRepo})
    : super(const TeamChallengesInitial());

  final MatchesRepo matchesRepo;

  Future<void> load(String teamId) async {
    emitIfOpen(const TeamChallengesLoading());
    final result = await matchesRepo.getTeamChallenges(teamId);
    result.when(
      success: (items) => emitIfOpen(TeamChallengesSuccess(items)),
      failure: (failure) => emitIfOpen(TeamChallengesError(failure.message)),
    );
  }
}

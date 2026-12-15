import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_result.dart';
import '../../data/models/challenge_event_model.dart';
import '../../domain/repos/matches_repo.dart';

sealed class ChallengeHistoryState {
  const ChallengeHistoryState();
}

class ChallengeHistoryInitial extends ChallengeHistoryState {
  const ChallengeHistoryInitial();
}

class ChallengeHistoryLoading extends ChallengeHistoryState {
  const ChallengeHistoryLoading();
}

class ChallengeHistorySuccess extends ChallengeHistoryState {
  const ChallengeHistorySuccess(this.items);

  final List<ChallengeEventModel> items;
}

class ChallengeHistoryError extends ChallengeHistoryState {
  const ChallengeHistoryError(this.message);

  final String message;
}

class ChallengeHistoryCubit extends Cubit<ChallengeHistoryState> {
  ChallengeHistoryCubit({required this.matchesRepo})
    : super(const ChallengeHistoryInitial());

  final MatchesRepo matchesRepo;

  Future<void> load(String challengeId) async {
    emit(const ChallengeHistoryLoading());
    final result = await matchesRepo.getChallengeHistory(challengeId);
    if (isClosed) return;
    result.when(
      success: (items) => emit(ChallengeHistorySuccess(items)),
      failure: (failure) => emit(ChallengeHistoryError(failure.message)),
    );
  }
}

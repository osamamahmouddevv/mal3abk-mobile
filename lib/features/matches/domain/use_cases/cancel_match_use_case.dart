import '../../../../core/network/api_result.dart';
import '../../data/models/cancel_match_request_body.dart';
import '../repos/matches_repo.dart';

class CancelMatchUseCase {
  const CancelMatchUseCase({required this.matchesRepo});

  final MatchesRepo matchesRepo;

  Future<ApiResult<void>> call(
    String matchId, {
    required String teamId,
    String? reason,
  }) => matchesRepo.cancelMatch(
    matchId,
    teamId: teamId,
    body: CancelMatchRequestBody(reason: reason),
  );
}

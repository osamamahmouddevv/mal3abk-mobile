import '../../../../core/location/location_service.dart';
import '../../../../core/network/api_failure_mapper.dart';
import '../../../../core/network/api_result.dart';
import '../../domain/repos/matches_repo.dart';
import '../apis/matches_api_service.dart';
import '../models/external_venue_suggestion_model.dart';
import '../models/cancel_challenge_request_body.dart';
import '../models/challenge_event_model.dart';
import '../models/cancel_match_request_body.dart';
import '../models/global_challenges_page_model.dart';
import '../models/link_match_booking_request_body.dart';
import '../models/match_model.dart';
import '../models/match_attendance_model.dart';
import '../models/match_page_model.dart';
import '../models/propose_new_time_request_body.dart';
import '../models/respond_to_challenge_request_body.dart';
import '../models/send_challenge_request_body.dart';
import '../models/submit_match_result_request_body.dart';
import '../models/team_challenge_model.dart';
import '../models/verify_match_result_request_body.dart';
import '../models/update_match_attendance_request_body.dart';

class MatchesRepoImpl implements MatchesRepo {
  MatchesRepoImpl({required this.matchesApiService});

  final MatchesApiService matchesApiService;

  Future<ApiResult<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return ApiResult.success(await call());
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<TeamChallengeModel>> sendChallenge(
    SendChallengeRequestBody body,
  ) => _guard(() => matchesApiService.sendChallenge(body));

  @override
  Future<ApiResult<TeamChallengeModel>> getChallenge(String challengeId) =>
      _guard(() => matchesApiService.getChallenge(challengeId));

  @override
  Future<ApiResult<List<ChallengeEventModel>>> getChallengeHistory(
    String challengeId,
  ) => _guard(() => matchesApiService.getChallengeHistory(challengeId));

  @override
  Future<ApiResult<TeamChallengeModel>> respondToChallenge(
    String challengeId,
    RespondToChallengeRequestBody body,
  ) => _guard(() => matchesApiService.respondToChallenge(challengeId, body));

  @override
  Future<ApiResult<TeamChallengeModel>> cancelChallenge(
    String challengeId,
    CancelChallengeRequestBody body,
  ) => _guard(() => matchesApiService.cancelChallenge(challengeId, body));

  @override
  Future<ApiResult<List<TeamChallengeModel>>> getTeamChallenges(
    String teamId,
  ) => _guard(() => matchesApiService.getTeamChallenges(teamId));

  @override
  Future<ApiResult<GlobalChallengesPageModel>> getAllChallenges({
    ChallengeStatus? status,
    int page = 1,
    int pageSize = 20,
  }) => _guard(
    () => matchesApiService.getAllChallenges(
      status: status?.apiValue,
      page: page,
      pageSize: pageSize,
    ),
  );

  @override
  Future<ApiResult<MatchPageModel>> getUpcomingMatches({String? teamId}) =>
      _guard(() => matchesApiService.getUpcomingMatches(teamId: teamId));

  @override
  Future<ApiResult<MatchPageModel>> getMatchHistory({
    required String teamId,
    int pageSize = 20,
  }) => _guard(
    () => matchesApiService.getMatchHistory(teamId: teamId, pageSize: pageSize),
  );

  @override
  Future<ApiResult<MatchModel>> getMatch(String matchId) =>
      _guard(() => matchesApiService.getMatch(matchId));

  @override
  Future<ApiResult<MatchAttendanceSummaryModel>> getMatchAttendance(
    String matchId,
  ) => _guard(() => matchesApiService.getMatchAttendance(matchId));

  @override
  Future<ApiResult<MatchAttendanceSummaryModel>> updateMatchAttendance(
    String matchId,
    UpdateMatchAttendanceRequestBody body,
  ) => _guard(() => matchesApiService.updateMatchAttendance(matchId, body));

  @override
  Future<ApiResult<void>> cancelMatch(
    String matchId, {
    required String teamId,
    CancelMatchRequestBody body = const CancelMatchRequestBody(),
  }) => _guard(() => matchesApiService.cancelMatch(matchId, teamId, body));

  @override
  Future<ApiResult<MatchModel>> linkMatchBooking(
    String matchId, {
    required String teamId,
    required String bookingId,
  }) => _guard(
    () => matchesApiService.linkMatchBooking(
      matchId,
      teamId,
      LinkMatchBookingRequestBody(bookingId: bookingId),
    ),
  );

  @override
  Future<ApiResult<MatchModel>> setVenueBooked(
    String matchId, {
    required String teamId,
    required bool booked,
  }) => _guard(
    () => booked
        ? matchesApiService.confirmVenueBooking(matchId, teamId)
        : matchesApiService.reopenVenueBooking(matchId, teamId),
  );

  @override
  Future<ApiResult<List<ExternalVenueSuggestionModel>>> suggestExternalVenues({
    String? query,
    GeoPoint? near,
  }) => _guard(
    () => matchesApiService.suggestExternalVenues(
      query: query == null || query.trim().isEmpty ? null : query.trim(),
      lat: near?.latitude,
      lng: near?.longitude,
    ),
  );

  @override
  Future<ApiResult<TeamChallengeModel>> proposeNewTime(
    String matchId, {
    required String teamId,
    required DateTime newStartUtc,
    int? durationMinutes,
    String? pitchId,
  }) => _guard(
    () => matchesApiService.proposeNewTime(
      matchId,
      teamId,
      ProposeNewTimeRequestBody(
        newStartUtc: newStartUtc.toUtc(),
        durationMinutes: durationMinutes,
        pitchId: pitchId,
      ),
    ),
  );

  @override
  Future<ApiResult<MatchModel>> submitResult(
    String matchId, {
    required String teamId,
    required int homeScore,
    required int awayScore,
  }) => _guard(
    () => matchesApiService.submitResult(
      matchId,
      teamId,
      SubmitMatchResultRequestBody(homeScore: homeScore, awayScore: awayScore),
    ),
  );

  @override
  Future<ApiResult<MatchModel>> verifyResult(
    String matchId, {
    required String teamId,
    required MatchVerificationAction action,
    String? disputeReason,
  }) => _guard(
    () => matchesApiService.verifyResult(
      matchId,
      teamId,
      VerifyMatchResultRequestBody(
        action: action,
        disputeReason: disputeReason,
      ),
    ),
  );
}

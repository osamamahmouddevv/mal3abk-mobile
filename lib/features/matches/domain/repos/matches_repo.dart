import '../../../../core/location/location_service.dart';
import '../../../../core/network/api_result.dart';
import '../../data/models/external_venue_suggestion_model.dart';
import '../../data/models/global_challenges_page_model.dart';
import '../../data/models/match_model.dart';
import '../../data/models/match_attendance_model.dart';
import '../../data/models/match_page_model.dart';
import '../../data/models/respond_to_challenge_request_body.dart';
import '../../data/models/cancel_challenge_request_body.dart';
import '../../data/models/challenge_event_model.dart';
import '../../data/models/cancel_match_request_body.dart';
import '../../data/models/send_challenge_request_body.dart';
import '../../data/models/team_challenge_model.dart';
import '../../data/models/verify_match_result_request_body.dart';
import '../../data/models/update_match_attendance_request_body.dart';

abstract class MatchesRepo {
  Future<ApiResult<TeamChallengeModel>> sendChallenge(
    SendChallengeRequestBody body,
  );

  Future<ApiResult<TeamChallengeModel>> getChallenge(String challengeId);

  Future<ApiResult<List<ChallengeEventModel>>> getChallengeHistory(
    String challengeId,
  );

  Future<ApiResult<TeamChallengeModel>> respondToChallenge(
    String challengeId,
    RespondToChallengeRequestBody body,
  );

  Future<ApiResult<TeamChallengeModel>> cancelChallenge(
    String challengeId,
    CancelChallengeRequestBody body,
  );

  Future<ApiResult<List<TeamChallengeModel>>> getTeamChallenges(String teamId);

  Future<ApiResult<GlobalChallengesPageModel>> getAllChallenges({
    ChallengeStatus? status,
    int page = 1,
    int pageSize = 20,
  });

  Future<ApiResult<MatchPageModel>> getUpcomingMatches({String? teamId});

  Future<ApiResult<MatchPageModel>> getMatchHistory({
    required String teamId,
    int pageSize = 20,
  });

  Future<ApiResult<MatchModel>> getMatch(String matchId);

  Future<ApiResult<MatchAttendanceSummaryModel>> getMatchAttendance(
    String matchId,
  );

  Future<ApiResult<MatchAttendanceSummaryModel>> updateMatchAttendance(
    String matchId,
    UpdateMatchAttendanceRequestBody body,
  );

  Future<ApiResult<void>> cancelMatch(
    String matchId, {
    required String teamId,
    CancelMatchRequestBody body = const CancelMatchRequestBody(),
  });

  Future<ApiResult<MatchModel>> linkMatchBooking(
    String matchId, {
    required String teamId,
    required String bookingId,
  });

  /// A member of [teamId] says the pitch outside Mal3abk is booked, or that
  /// the booking fell through when [booked] is false.
  Future<ApiResult<MatchModel>> setVenueBooked(
    String matchId, {
    required String teamId,
    required bool booked,
  });

  Future<ApiResult<List<ExternalVenueSuggestionModel>>> suggestExternalVenues({
    String? query,
    GeoPoint? near,
  });

  /// After the match's hour was booked by someone else: propose another hour
  /// at the same venue as a new challenge; the match is called off for nobody.
  Future<ApiResult<TeamChallengeModel>> proposeNewTime(
    String matchId, {
    required String teamId,
    required DateTime newStartUtc,
    int? durationMinutes,
    String? pitchId,
  });

  Future<ApiResult<MatchModel>> submitResult(
    String matchId, {
    required String teamId,
    required int homeScore,
    required int awayScore,
  });

  Future<ApiResult<MatchModel>> verifyResult(
    String matchId, {
    required String teamId,
    required MatchVerificationAction action,
    String? disputeReason,
  });
}

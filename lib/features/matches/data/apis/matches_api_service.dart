import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../../core/network/api_constants.dart';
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
import '../models/update_match_attendance_request_body.dart';
import '../models/team_challenge_model.dart';
import '../models/verify_match_result_request_body.dart';

part 'matches_api_service.g.dart';

@RestApi()
abstract class MatchesApiService {
  factory MatchesApiService(Dio dio, {String? baseUrl}) = _MatchesApiService;

  @POST(ApiConstants.challenges)
  Future<TeamChallengeModel> sendChallenge(
    @Body() SendChallengeRequestBody body,
  );

  @GET(ApiConstants.challengeDetails)
  Future<TeamChallengeModel> getChallenge(@Path('id') String challengeId);

  @GET(ApiConstants.challengeHistory)
  Future<List<ChallengeEventModel>> getChallengeHistory(
    @Path('id') String challengeId,
  );

  @POST(ApiConstants.respondToChallenge)
  Future<TeamChallengeModel> respondToChallenge(
    @Path('id') String challengeId,
    @Body() RespondToChallengeRequestBody body,
  );

  @POST(ApiConstants.cancelChallenge)
  Future<TeamChallengeModel> cancelChallenge(
    @Path('id') String challengeId,
    @Body() CancelChallengeRequestBody body,
  );

  @GET(ApiConstants.challenges)
  Future<GlobalChallengesPageModel> getAllChallenges({
    @Query('status') int? status,
    @Query('page') int page = 1,
    @Query('pageSize') int pageSize = 20,
  });

  @GET(ApiConstants.teamChallenges)
  Future<List<TeamChallengeModel>> getTeamChallenges(@Path('id') String teamId);

  @GET(ApiConstants.upcomingMatches)
  Future<MatchPageModel> getUpcomingMatches({
    @Query('teamId') String? teamId,
    @Query('page') int page = 1,
    @Query('pageSize') int pageSize = 20,
  });

  @GET(ApiConstants.matchHistory)
  Future<MatchPageModel> getMatchHistory({
    @Query('teamId') String? teamId,
    @Query('page') int page = 1,
    @Query('pageSize') int pageSize = 20,
  });

  @GET(ApiConstants.matchDetails)
  Future<MatchModel> getMatch(@Path('id') String matchId);

  @GET(ApiConstants.matchAttendance)
  Future<MatchAttendanceSummaryModel> getMatchAttendance(
    @Path('id') String matchId,
  );

  @PUT(ApiConstants.matchAttendance)
  Future<MatchAttendanceSummaryModel> updateMatchAttendance(
    @Path('id') String matchId,
    @Body() UpdateMatchAttendanceRequestBody body,
  );

  @POST(ApiConstants.cancelMatch)
  Future<void> cancelMatch(
    @Path('id') String matchId,
    @Query('teamId') String teamId,
    @Body() CancelMatchRequestBody body,
  );

  @POST(ApiConstants.proposeNewMatchTime)
  Future<TeamChallengeModel> proposeNewTime(
    @Path('id') String matchId,
    @Query('teamId') String teamId,
    @Body() ProposeNewTimeRequestBody body,
  );

  @POST(ApiConstants.linkMatchBooking)
  Future<MatchModel> linkMatchBooking(
    @Path('id') String matchId,
    @Query('teamId') String teamId,
    @Body() LinkMatchBookingRequestBody body,
  );

  @POST(ApiConstants.confirmVenueBooking)
  Future<MatchModel> confirmVenueBooking(
    @Path('id') String matchId,
    @Query('teamId') String teamId,
  );

  @POST(ApiConstants.reopenVenueBooking)
  Future<MatchModel> reopenVenueBooking(
    @Path('id') String matchId,
    @Query('teamId') String teamId,
  );

  @GET(ApiConstants.externalVenueSuggestions)
  Future<List<ExternalVenueSuggestionModel>> suggestExternalVenues({
    @Query('q') String? query,
    @Query('lat') double? lat,
    @Query('lng') double? lng,
    @Query('limit') int? limit,
  });

  @POST(ApiConstants.matchResults)
  Future<MatchModel> submitResult(
    @Path('id') String matchId,
    @Query('teamId') String teamId,
    @Body() SubmitMatchResultRequestBody body,
  );

  @POST(ApiConstants.verifyMatchResult)
  Future<MatchModel> verifyResult(
    @Path('id') String matchId,
    @Query('teamId') String teamId,
    @Body() VerifyMatchResultRequestBody body,
  );
}

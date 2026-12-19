import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../../core/network/api_constants.dart';
import '../models/accept_team_invitation_request_body.dart';
import '../models/create_team_invitation_request_body.dart';
import '../models/create_team_request_body.dart';
import '../models/captaincy_offer_model.dart';
import '../models/join_team_request_body.dart';
import '../models/team_detail_model.dart';
import '../models/team_discovery_page_model.dart';
import '../models/team_invitation_model.dart';
import '../models/team_invite_preview_model.dart';
import '../models/pending_team_invitation_model.dart';
import '../models/team_name_availability_model.dart';
import '../models/team_join_request_model.dart';
import '../models/team_leaderboard_page_model.dart';
import '../models/team_profile_model.dart';
import '../models/team_summary_model.dart';
import '../models/tactics_board_model.dart';
import '../models/transfer_captaincy_request_body.dart';
import '../models/update_member_role_request_body.dart';
import '../models/update_team_settings_request_body.dart';
import '../models/update_team_profile_request_body.dart';
import '../models/respond_captaincy_offer_request_body.dart';

part 'teams_api_service.g.dart';

@RestApi()
abstract class TeamsApiService {
  factory TeamsApiService(Dio dio, {String? baseUrl}) = _TeamsApiService;

  @GET(ApiConstants.myTeams)
  Future<List<TeamSummaryModel>> getMyTeams();

  @GET(ApiConstants.teams)
  Future<TeamDiscoveryPageModel> discoverTeams({
    @Query('search') String? search,
    @Query('governorate') String? governorate,
    @Query('city') String? city,
    @Query('district') String? district,
    @Query('minRating') double? minRating,
    @Query('maxRating') double? maxRating,
    @Query('minAge') int? minAge,
    @Query('maxAge') int? maxAge,
    @Query('isRecruiting') bool? isRecruiting,
    @Query('isOpenForChallenges') bool? isOpenForChallenges,
    @Query('sortBy') String? sortBy,
    @Query('page') int page = 1,
    @Query('pageSize') int pageSize = 10,
  });

  @GET(ApiConstants.teamNameAvailability)
  Future<TeamNameAvailabilityModel> checkTeamNameAvailability({
    @Query('name') required String name,
    @Query('city') required String city,
  });

  @GET(ApiConstants.teamDetail)
  Future<TeamDetailModel> getTeam(@Path('id') String teamId);

  @GET(ApiConstants.teamProfile)
  Future<TeamProfileModel> getTeamProfile(@Path('id') String teamId);

  @POST(ApiConstants.teamFairPlayReport)
  Future<void> submitFairPlayReport(
    @Path('id') String reportedTeamId,
    @Body() Map<String, dynamic> body,
  );

  @PUT(ApiConstants.updateTeamProfile)
  Future<void> updateTeamProfile(
    @Path('id') String teamId,
    @Body() UpdateTeamProfileRequestBody body,
  );

  @PUT(ApiConstants.teamTactics)
  Future<void> saveTactics(
    @Path('id') String teamId,
    @Body() TacticsBoardModel body,
  );

  @POST(ApiConstants.teams)
  Future<TeamDetailModel> createTeam(@Body() CreateTeamRequestBody body);

  @POST(ApiConstants.acceptTeamInvitation)
  Future<TeamDetailModel> acceptInvitation(
    @Body() AcceptTeamInvitationRequestBody body,
  );

  @GET(ApiConstants.teamInvitationPreview)
  Future<TeamInvitePreviewModel> previewInvitation(@Path('code') String code);

  @POST(ApiConstants.teamInvitations)
  Future<TeamInvitationModel> createInvitation(
    @Path('id') String teamId,
    @Body() CreateTeamInvitationRequestBody body,
  );

  @GET(ApiConstants.pendingTeamInvitations)
  Future<List<PendingTeamInvitationModel>> getPendingInvitations(
    @Path('id') String teamId,
  );

  @DELETE(ApiConstants.cancelTeamInvitation)
  Future<void> cancelInvitation(
    @Path('id') String teamId,
    @Path('invitationId') String invitationId,
  );

  @POST(ApiConstants.teamJoinRequests)
  Future<TeamJoinRequestModel> requestToJoin(
    @Path('id') String teamId,
    @Body() JoinTeamRequestBody body,
  );

  @GET(ApiConstants.teamJoinRequests)
  Future<List<TeamJoinRequestModel>> getJoinRequests(
    @Path('id') String teamId, {
    @Query('status') int? status,
  });

  @POST(ApiConstants.approveJoinRequest)
  Future<void> approveJoinRequest(
    @Path('id') String teamId,
    @Path('requestId') String requestId,
  );

  @POST(ApiConstants.declineJoinRequest)
  Future<void> declineJoinRequest(
    @Path('id') String teamId,
    @Path('requestId') String requestId,
  );

  @POST(ApiConstants.leaveTeam)
  Future<void> leaveTeam(@Path('id') String teamId);

  @DELETE(ApiConstants.teamMember)
  Future<void> removeMember(
    @Path('id') String teamId,
    @Path('playerId') String playerId,
  );

  @PUT(ApiConstants.teamSettings)
  Future<void> updateSettings(
    @Path('id') String teamId,
    @Body() UpdateTeamSettingsRequestBody body,
  );

  @PUT(ApiConstants.teamMemberRole)
  Future<void> updateMemberRole(
    @Path('id') String teamId,
    @Path('playerId') String playerId,
    @Body() UpdateMemberRoleRequestBody body,
  );

  @POST(ApiConstants.transferCaptaincy)
  Future<void> transferCaptaincy(
    @Path('id') String teamId,
    @Body() TransferCaptaincyRequestBody body,
  );

  @POST(ApiConstants.captaincyOffers)
  Future<CaptaincyOfferModel> createCaptaincyOffer(
    @Path('id') String teamId,
    @Body() Map<String, dynamic> body,
  );

  @GET(ApiConstants.pendingCaptaincyOffer)
  Future<CaptaincyOfferModel?> getPendingCaptaincyOffer(
    @Path('id') String teamId,
  );

  @POST(ApiConstants.respondCaptaincyOffer)
  Future<CaptaincyOfferModel> respondCaptaincyOffer(
    @Path('id') String teamId,
    @Path('offerId') String offerId,
    @Body() RespondCaptaincyOfferRequestBody body,
  );

  @DELETE(ApiConstants.cancelCaptaincyOffer)
  Future<void> cancelCaptaincyOffer(
    @Path('id') String teamId,
    @Path('offerId') String offerId,
  );

  @GET(ApiConstants.leaderboard)
  Future<TeamLeaderboardPageModel> getLeaderboard({
    @Query('governorate') String? governorate,
    @Query('page') int page = 1,
    @Query('pageSize') int pageSize = 10,
  });
}

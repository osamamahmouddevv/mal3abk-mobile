import 'dart:typed_data';

import '../../../../core/network/api_result.dart';
import '../../data/models/create_team_request_body.dart';
import '../../data/models/team_detail_model.dart';
import '../../data/models/team_discovery_page_model.dart';
import '../../data/models/team_invitation_model.dart';
import '../../data/models/team_invite_preview_model.dart';
import '../../data/models/pending_team_invitation_model.dart';
import '../../data/models/team_join_request_model.dart';
import '../../data/models/team_leaderboard_page_model.dart';
import '../../data/models/team_profile_model.dart';
import '../../data/models/team_summary_model.dart';
import '../../data/models/team_name_availability_model.dart';
import '../../data/models/captaincy_offer_model.dart';
import '../../data/models/update_team_settings_request_body.dart';
import '../../data/models/update_team_profile_request_body.dart';
import '../../data/models/team_discovery_filters.dart';

abstract class TeamsRepo {
  Future<ApiResult<List<TeamSummaryModel>>> getMyTeams();
  Future<ApiResult<TeamDiscoveryPageModel>> discoverTeams({
    String? search,
    TeamDiscoveryFilters filters = const TeamDiscoveryFilters(),
    String? governorate,
    bool? isRecruiting,
    bool? isOpenForChallenges,
    int page = 1,
  });
  Future<ApiResult<TeamNameAvailabilityModel>> checkTeamNameAvailability({
    required String name,
    required String city,
  });
  Future<ApiResult<TeamDetailModel>> getTeam(String teamId);
  Future<ApiResult<TeamProfileModel>> getTeamProfile(String teamId);
  Future<ApiResult<void>> submitFairPlayReport(
    String reportedTeamId, {
    required String reporterTeamId,
    required int category,
    required String description,
    String? challengeId,
  });
  Future<ApiResult<void>> updateTeamProfile(
    String teamId,
    UpdateTeamProfileRequestBody body,
  );
  Future<ApiResult<TeamDetailModel>> createTeam(CreateTeamRequestBody body);
  Future<ApiResult<String>> uploadTeamLogo(Uint8List bytes);
  Future<ApiResult<TeamDetailModel>> acceptInvitation(String inviteCode);
  Future<ApiResult<TeamInvitePreviewModel>> previewInvitation(String code);
  Future<ApiResult<TeamInvitationModel>> createInvitation(
    String teamId, {
    String? invitedPlayerId,
  });
  Future<ApiResult<TeamJoinRequestModel>> requestToJoin(
    String teamId, {
    String? message,
  });
  Future<ApiResult<List<TeamJoinRequestModel>>> getPendingJoinRequests(
    String teamId,
  );
  Future<ApiResult<List<PendingTeamInvitationModel>>> getPendingInvitations(
    String teamId,
  );
  Future<ApiResult<void>> cancelInvitation(String teamId, String invitationId);
  Future<ApiResult<void>> approveJoinRequest(String teamId, String requestId);
  Future<ApiResult<void>> declineJoinRequest(String teamId, String requestId);
  Future<ApiResult<void>> leaveTeam(String teamId);
  Future<ApiResult<void>> removeMember(String teamId, String playerId);
  Future<ApiResult<void>> updateSettings(
    String teamId,
    UpdateTeamSettingsRequestBody body,
  );

  /// [role] is 2 (vice-captain) or 3 (member).
  Future<ApiResult<void>> updateMemberRole(
    String teamId,
    String playerId,
    int role,
  );
  Future<ApiResult<void>> transferCaptaincy(
    String teamId,
    String newCaptainPlayerId,
  );
  Future<ApiResult<CaptaincyOfferModel>> createCaptaincyOffer(
    String teamId,
    String toPlayerId,
  );
  Future<ApiResult<CaptaincyOfferModel?>> getPendingCaptaincyOffer(
    String teamId,
  );
  Future<ApiResult<CaptaincyOfferModel>> respondCaptaincyOffer(
    String teamId,
    String offerId,
    bool accept,
  );
  Future<ApiResult<void>> cancelCaptaincyOffer(String teamId, String offerId);
  Future<ApiResult<TeamLeaderboardPageModel>> getLeaderboard({
    String? governorate,
    int page = 1,
  });
}

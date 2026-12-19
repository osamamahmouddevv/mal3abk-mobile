import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../../core/network/api_failure_mapper.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/network/app_api_failure.dart';
import '../../../../core/utils/image_sanitizer.dart';
import '../../../profile/data/apis/profile_api_service.dart';
import '../../../profile/data/models/create_upload_request_body.dart';
import '../../domain/repos/teams_repo.dart';
import '../apis/teams_api_service.dart';
import '../models/accept_team_invitation_request_body.dart';
import '../models/captaincy_offer_model.dart';
import '../models/create_team_invitation_request_body.dart';
import '../models/create_team_request_body.dart';
import '../models/join_team_request_body.dart';
import '../models/team_detail_model.dart';
import '../models/team_discovery_page_model.dart';
import '../models/team_invitation_model.dart';
import '../models/team_invite_preview_model.dart';
import '../models/pending_team_invitation_model.dart';
import '../models/team_join_request_model.dart';
import '../models/team_leaderboard_page_model.dart';
import '../models/team_profile_model.dart';
import '../models/team_summary_model.dart';
import '../models/team_name_availability_model.dart';
import '../models/transfer_captaincy_request_body.dart';
import '../models/respond_captaincy_offer_request_body.dart';
import '../models/update_member_role_request_body.dart';
import '../models/update_team_settings_request_body.dart';
import '../models/update_team_profile_request_body.dart';
import '../models/team_discovery_filters.dart';

class TeamsRepoImpl implements TeamsRepo {
  TeamsRepoImpl({
    required this.teamsApiService,
    this.dio,
    this.profileApiService,
  });

  static const int pendingJoinRequestStatus = 1;

  final TeamsApiService teamsApiService;
  final Dio? dio;
  final ProfileApiService? profileApiService;
  final ImageSanitizer imageSanitizer = const ImageSanitizer();

  @override
  Future<ApiResult<List<TeamSummaryModel>>> getMyTeams() async {
    try {
      return ApiResult.success(await teamsApiService.getMyTeams());
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<TeamDiscoveryPageModel>> discoverTeams({
    String? search,
    TeamDiscoveryFilters filters = const TeamDiscoveryFilters(),
    String? governorate,
    bool? isRecruiting,
    bool? isOpenForChallenges,
    int page = 1,
  }) async {
    try {
      final effectiveFilters = TeamDiscoveryFilters(
        city: filters.city,
        governorate: governorate ?? filters.governorate,
        district: filters.district,
        minRating: filters.minRating,
        maxRating: filters.maxRating,
        minAge: filters.minAge,
        maxAge: filters.maxAge,
        isRecruiting: isRecruiting ?? filters.isRecruiting,
        isOpenForChallenges: isOpenForChallenges ?? filters.isOpenForChallenges,
        sortBy: filters.sortBy,
      );
      return ApiResult.success(
        await teamsApiService.discoverTeams(
          search: search,
          governorate: effectiveFilters.governorate,
          city: effectiveFilters.city,
          district: effectiveFilters.district,
          minRating: effectiveFilters.minRating,
          maxRating: effectiveFilters.maxRating,
          minAge: effectiveFilters.minAge,
          maxAge: effectiveFilters.maxAge,
          isRecruiting: effectiveFilters.isRecruiting,
          isOpenForChallenges: effectiveFilters.isOpenForChallenges,
          sortBy: effectiveFilters.sortBy,
          page: page,
        ),
      );
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<TeamNameAvailabilityModel>> checkTeamNameAvailability({
    required String name,
    required String city,
  }) async {
    try {
      return ApiResult.success(
        await teamsApiService.checkTeamNameAvailability(name: name, city: city),
      );
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<TeamDetailModel>> getTeam(String teamId) async {
    try {
      return ApiResult.success(await teamsApiService.getTeam(teamId));
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<TeamProfileModel>> getTeamProfile(String teamId) async {
    try {
      return ApiResult.success(await teamsApiService.getTeamProfile(teamId));
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<void>> submitFairPlayReport(
    String reportedTeamId, {
    required String reporterTeamId,
    required int category,
    required String description,
    String? challengeId,
  }) async {
    try {
      final body = <String, dynamic>{
        'reporterTeamId': reporterTeamId,
        'category': category,
        'description': description,
      };
      if (challengeId != null) body['challengeId'] = challengeId;
      await teamsApiService.submitFairPlayReport(reportedTeamId, body);
      return const ApiResult.success(null);
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<void>> updateTeamProfile(
    String teamId,
    UpdateTeamProfileRequestBody body,
  ) async {
    try {
      await teamsApiService.updateTeamProfile(teamId, body);
      return const ApiResult.success(null);
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<TeamDetailModel>> createTeam(
    CreateTeamRequestBody body,
  ) async {
    try {
      return ApiResult.success(await teamsApiService.createTeam(body));
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<String>> uploadTeamLogo(Uint8List bytes) async {
    try {
      final clean = await imageSanitizer.sanitize(bytes);
      if (clean == null) {
        return const ApiResult.failure(
          AppApiFailure(message: 'errors.media.invalid_image'),
        );
      }
      final uploadApi = profileApiService;
      final uploadDio = dio;
      if (uploadApi == null || uploadDio == null) {
        return const ApiResult.failure(
          AppApiFailure(message: 'errors.unknown'),
        );
      }
      final ticket = await uploadApi.createUpload(
        const CreateUploadRequestBody(purpose: MediaPurpose.teamLogo),
      );
      if (ticket.maxBytes != null && clean.length > ticket.maxBytes!) {
        return const ApiResult.failure(
          AppApiFailure(message: 'errors.media.too_large'),
        );
      }
      await uploadDio.put<void>(
        ticket.uploadUrl.startsWith('/') || ticket.uploadUrl.startsWith('http')
            ? ticket.uploadUrl
            : '/${ticket.uploadUrl}',
        data: clean,
        options: Options(
          headers: {
            Headers.contentTypeHeader: ImageSanitizer.contentType,
            Headers.contentLengthHeader: clean.length,
          },
        ),
      );
      return ApiResult.success(ticket.mediaId);
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<TeamDetailModel>> acceptInvitation(String inviteCode) async {
    try {
      return ApiResult.success(
        await teamsApiService.acceptInvitation(
          AcceptTeamInvitationRequestBody(inviteCode: inviteCode),
        ),
      );
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<TeamInvitePreviewModel>> previewInvitation(
    String code,
  ) async {
    try {
      return ApiResult.success(await teamsApiService.previewInvitation(code));
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<TeamInvitationModel>> createInvitation(
    String teamId, {
    String? invitedPlayerId,
  }) async {
    try {
      return ApiResult.success(
        await teamsApiService.createInvitation(
          teamId,
          CreateTeamInvitationRequestBody(
            validityDays: 7,
            invitedPlayerId: invitedPlayerId,
          ),
        ),
      );
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<List<PendingTeamInvitationModel>>> getPendingInvitations(
    String teamId,
  ) async {
    try {
      return ApiResult.success(
        await teamsApiService.getPendingInvitations(teamId),
      );
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<void>> cancelInvitation(
    String teamId,
    String invitationId,
  ) async {
    try {
      await teamsApiService.cancelInvitation(teamId, invitationId);
      return const ApiResult.success(null);
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<TeamJoinRequestModel>> requestToJoin(
    String teamId, {
    String? message,
  }) async {
    try {
      return ApiResult.success(
        await teamsApiService.requestToJoin(
          teamId,
          JoinTeamRequestBody(message: message),
        ),
      );
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<List<TeamJoinRequestModel>>> getPendingJoinRequests(
    String teamId,
  ) async {
    try {
      return ApiResult.success(
        await teamsApiService.getJoinRequests(
          teamId,
          status: pendingJoinRequestStatus,
        ),
      );
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<void>> approveJoinRequest(
    String teamId,
    String requestId,
  ) async {
    try {
      await teamsApiService.approveJoinRequest(teamId, requestId);
      return const ApiResult.success(null);
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<void>> declineJoinRequest(
    String teamId,
    String requestId,
  ) async {
    try {
      await teamsApiService.declineJoinRequest(teamId, requestId);
      return const ApiResult.success(null);
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<void>> leaveTeam(String teamId) async {
    try {
      await teamsApiService.leaveTeam(teamId);
      return const ApiResult.success(null);
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<void>> removeMember(String teamId, String playerId) async {
    try {
      await teamsApiService.removeMember(teamId, playerId);
      return const ApiResult.success(null);
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<void>> updateSettings(
    String teamId,
    UpdateTeamSettingsRequestBody body,
  ) async {
    try {
      await teamsApiService.updateSettings(teamId, body);
      return const ApiResult.success(null);
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<void>> updateMemberRole(
    String teamId,
    String playerId,
    int role,
  ) async {
    try {
      await teamsApiService.updateMemberRole(
        teamId,
        playerId,
        UpdateMemberRoleRequestBody(role: role),
      );
      return const ApiResult.success(null);
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<void>> transferCaptaincy(
    String teamId,
    String newCaptainPlayerId,
  ) async {
    try {
      await teamsApiService.transferCaptaincy(
        teamId,
        TransferCaptaincyRequestBody(newCaptainPlayerId: newCaptainPlayerId),
      );
      return const ApiResult.success(null);
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<CaptaincyOfferModel>> createCaptaincyOffer(
    String teamId,
    String toPlayerId,
  ) async {
    try {
      return ApiResult.success(
        await teamsApiService.createCaptaincyOffer(teamId, {
          'toPlayerId': toPlayerId,
        }),
      );
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<CaptaincyOfferModel?>> getPendingCaptaincyOffer(
    String teamId,
  ) async {
    try {
      return ApiResult.success(
        await teamsApiService.getPendingCaptaincyOffer(teamId),
      );
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<CaptaincyOfferModel>> respondCaptaincyOffer(
    String teamId,
    String offerId,
    bool accept,
  ) async {
    try {
      return ApiResult.success(
        await teamsApiService.respondCaptaincyOffer(
          teamId,
          offerId,
          RespondCaptaincyOfferRequestBody(accept: accept),
        ),
      );
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<void>> cancelCaptaincyOffer(
    String teamId,
    String offerId,
  ) async {
    try {
      await teamsApiService.cancelCaptaincyOffer(teamId, offerId);
      return const ApiResult.success(null);
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }

  @override
  Future<ApiResult<TeamLeaderboardPageModel>> getLeaderboard({
    String? governorate,
    int page = 1,
  }) async {
    try {
      return ApiResult.success(
        await teamsApiService.getLeaderboard(
          governorate: governorate,
          page: page,
        ),
      );
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }
}

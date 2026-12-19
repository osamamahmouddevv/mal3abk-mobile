import 'dart:typed_data';

import '../../../../core/network/api_result.dart';
import '../../data/models/team_profile_model.dart';
import '../../data/models/update_team_profile_request_body.dart';
import '../repos/teams_repo.dart';

class UpdateTeamProfileUseCase {
  UpdateTeamProfileUseCase({required this.teamsRepo});

  final TeamsRepo teamsRepo;

  Future<ApiResult<void>> call({
    required TeamProfileModel profile,
    required UpdateTeamProfileRequestBody body,
    Uint8List? logoBytes,
    required bool removeLogo,
  }) async {
    String? logoMediaId;
    if (logoBytes != null) {
      final upload = await teamsRepo.uploadTeamLogo(logoBytes);
      switch (upload) {
        case Success(data: final mediaId):
          logoMediaId = mediaId;
        case ApiFailure(failure: final failure):
          return ApiResult.failure(failure);
      }
    }

    return teamsRepo.updateTeamProfile(
      profile.id,
      UpdateTeamProfileRequestBody(
        name: body.name.trim(),
        description: body.description?.trim().isEmpty ?? true
            ? null
            : body.description?.trim(),
        city: body.city,
        governorate: body.governorate,
        district: body.district,
        logoMediaId: logoMediaId,
        removeLogo: removeLogo,
        teamColor: body.teamColor,
        isPublic: profile.isPublic,
        isRecruiting: profile.isRecruiting,
        isOpenForChallenges: profile.isOpenForChallenges,
      ),
    );
  }
}

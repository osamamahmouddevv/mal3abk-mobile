import 'package:json_annotation/json_annotation.dart';

part 'update_team_profile_request_body.g.dart';

@JsonSerializable()
class UpdateTeamProfileRequestBody {
  const UpdateTeamProfileRequestBody({
    required this.name,
    required this.description,
    required this.city,
    required this.governorate,
    required this.district,
    required this.logoMediaId,
    required this.removeLogo,
    required this.teamColor,
    required this.isPublic,
    required this.isRecruiting,
    required this.isOpenForChallenges,
  });

  final String name;
  final String? description;
  final String city;
  final String governorate;
  final String? district;
  final String? logoMediaId;
  final bool removeLogo;
  final String? teamColor;
  final bool isPublic;
  final bool isRecruiting;
  final bool isOpenForChallenges;

  factory UpdateTeamProfileRequestBody.fromJson(Map<String, dynamic> json) =>
      _$UpdateTeamProfileRequestBodyFromJson(json);

  Map<String, dynamic> toJson() => _$UpdateTeamProfileRequestBodyToJson(this);
}

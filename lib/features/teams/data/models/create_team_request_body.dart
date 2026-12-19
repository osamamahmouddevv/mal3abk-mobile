import 'package:json_annotation/json_annotation.dart';

part 'create_team_request_body.g.dart';

@JsonSerializable()
class CreateTeamRequestBody {
  const CreateTeamRequestBody({
    required this.name,
    this.description,
    required this.city,
    required this.governorate,
    this.district,
    this.logoUrl,
    this.logoMediaId,
    this.teamColor,
    this.minPreferredAge,
    this.maxPreferredAge,
    this.isPublic,
    this.isRecruiting,
    this.isOpenForChallenges,
  });

  final String name;
  final String? description;
  final String city;
  final String governorate;
  final String? district;
  final String? logoUrl;
  final String? logoMediaId;
  final String? teamColor;
  final int? minPreferredAge;
  final int? maxPreferredAge;

  /// Applied by the server at creation; null keeps its default (true).
  final bool? isPublic;
  final bool? isRecruiting;
  final bool? isOpenForChallenges;

  factory CreateTeamRequestBody.fromJson(Map<String, dynamic> json) =>
      CreateTeamRequestBody(
        name: json['name'] as String,
        description: json['description'] as String?,
        city: json['city'] as String,
        governorate: json['governorate'] as String,
        district: json['district'] as String?,
        logoUrl: json['logoUrl'] as String?,
        logoMediaId: json['logoMediaId'] as String?,
        teamColor: json['teamColor'] as String?,
        minPreferredAge: (json['minPreferredAge'] as num?)?.toInt(),
        maxPreferredAge: (json['maxPreferredAge'] as num?)?.toInt(),
        isPublic: json['isPublic'] as bool?,
        isRecruiting: json['isRecruiting'] as bool?,
        isOpenForChallenges: json['isOpenForChallenges'] as bool?,
      );

  Map<String, dynamic> toJson() => _$CreateTeamRequestBodyToJson(this)
    ..['logoMediaId'] = logoMediaId
    ..['teamColor'] = teamColor;
}

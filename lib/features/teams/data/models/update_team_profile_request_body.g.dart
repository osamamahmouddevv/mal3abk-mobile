// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_team_profile_request_body.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateTeamProfileRequestBody _$UpdateTeamProfileRequestBodyFromJson(
  Map<String, dynamic> json,
) => UpdateTeamProfileRequestBody(
  name: json['name'] as String,
  description: json['description'] as String?,
  city: json['city'] as String,
  governorate: json['governorate'] as String,
  district: json['district'] as String?,
  logoMediaId: json['logoMediaId'] as String?,
  removeLogo: json['removeLogo'] as bool,
  teamColor: json['teamColor'] as String?,
  isPublic: json['isPublic'] as bool,
  isRecruiting: json['isRecruiting'] as bool,
  isOpenForChallenges: json['isOpenForChallenges'] as bool,
);

Map<String, dynamic> _$UpdateTeamProfileRequestBodyToJson(
  UpdateTeamProfileRequestBody instance,
) => <String, dynamic>{
  'name': instance.name,
  'description': instance.description,
  'city': instance.city,
  'governorate': instance.governorate,
  'district': instance.district,
  'logoMediaId': instance.logoMediaId,
  'removeLogo': instance.removeLogo,
  'teamColor': instance.teamColor,
  'isPublic': instance.isPublic,
  'isRecruiting': instance.isRecruiting,
  'isOpenForChallenges': instance.isOpenForChallenges,
};

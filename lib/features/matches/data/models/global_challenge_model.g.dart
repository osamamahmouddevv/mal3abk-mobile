// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'global_challenge_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GlobalChallengeModel _$GlobalChallengeModelFromJson(
  Map<String, dynamic> json,
) => GlobalChallengeModel(
  id: json['id'] as String,
  challengerTeamId: json['challengerTeamId'] as String,
  challengerTeamName: json['challengerTeamName'] as String,
  challengedTeamId: json['challengedTeamId'] as String,
  challengedTeamName: json['challengedTeamName'] as String,
  proposedDateUtc: DateTime.parse(json['proposedDateUtc'] as String),
  proposedDurationMinutes: (json['proposedDurationMinutes'] as num).toInt(),
  proposedVenueName: json['proposedVenueName'] as String?,
  status: $enumDecode(_$GlobalChallengeStatusEnumMap, json['status']),
  createdAtUtc: DateTime.parse(json['createdAtUtc'] as String),
);

Map<String, dynamic> _$GlobalChallengeModelToJson(
  GlobalChallengeModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'challengerTeamId': instance.challengerTeamId,
  'challengerTeamName': instance.challengerTeamName,
  'challengedTeamId': instance.challengedTeamId,
  'challengedTeamName': instance.challengedTeamName,
  'proposedDateUtc': instance.proposedDateUtc.toIso8601String(),
  'proposedDurationMinutes': instance.proposedDurationMinutes,
  'proposedVenueName': instance.proposedVenueName,
  'status': _$GlobalChallengeStatusEnumMap[instance.status]!,
  'createdAtUtc': instance.createdAtUtc.toIso8601String(),
};

const _$GlobalChallengeStatusEnumMap = {
  ChallengeStatus.pending: 1,
  ChallengeStatus.counterProposed: 2,
  ChallengeStatus.accepted: 3,
  ChallengeStatus.declined: 4,
  ChallengeStatus.cancelled: 5,
  ChallengeStatus.expired: 6,
};

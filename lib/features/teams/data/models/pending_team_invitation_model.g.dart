// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_team_invitation_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PendingTeamInvitationModel _$PendingTeamInvitationModelFromJson(
  Map<String, dynamic> json,
) => PendingTeamInvitationModel(
  id: json['id'] as String,
  teamId: json['teamId'] as String,
  invitedPlayerId: json['invitedPlayerId'] as String,
  invitedPlayerName: json['invitedPlayerName'] as String?,
  invitedPlayerAvatarUrl: json['invitedPlayerAvatarUrl'] as String?,
  createdAtUtc: DateTime.parse(json['createdAtUtc'] as String),
  expiresAtUtc: DateTime.parse(json['expiresAtUtc'] as String),
);

Map<String, dynamic> _$PendingTeamInvitationModelToJson(
  PendingTeamInvitationModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'teamId': instance.teamId,
  'invitedPlayerId': instance.invitedPlayerId,
  'invitedPlayerName': instance.invitedPlayerName,
  'invitedPlayerAvatarUrl': instance.invitedPlayerAvatarUrl,
  'createdAtUtc': instance.createdAtUtc.toIso8601String(),
  'expiresAtUtc': instance.expiresAtUtc.toIso8601String(),
};

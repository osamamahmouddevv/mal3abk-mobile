import 'package:json_annotation/json_annotation.dart';

part 'pending_team_invitation_model.g.dart';

@JsonSerializable()
class PendingTeamInvitationModel {
  const PendingTeamInvitationModel({
    required this.id,
    required this.teamId,
    required this.invitedPlayerId,
    this.invitedPlayerName,
    this.invitedPlayerAvatarUrl,
    required this.createdAtUtc,
    required this.expiresAtUtc,
  });

  final String id;
  final String teamId;
  final String invitedPlayerId;
  final String? invitedPlayerName;
  final String? invitedPlayerAvatarUrl;
  final DateTime createdAtUtc;
  final DateTime expiresAtUtc;

  factory PendingTeamInvitationModel.fromJson(Map<String, dynamic> json) =>
      _$PendingTeamInvitationModelFromJson(json);

  Map<String, dynamic> toJson() => _$PendingTeamInvitationModelToJson(this);
}

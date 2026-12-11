import 'package:json_annotation/json_annotation.dart';

import 'team_challenge_model.dart';

part 'global_challenge_model.g.dart';

@JsonSerializable()
class GlobalChallengeModel {
  const GlobalChallengeModel({
    required this.id,
    required this.challengerTeamId,
    required this.challengerTeamName,
    required this.challengedTeamId,
    required this.challengedTeamName,
    required this.proposedDateUtc,
    required this.proposedDurationMinutes,
    this.proposedVenueName,
    required this.status,
    required this.createdAtUtc,
  });

  final String id;
  final String challengerTeamId;
  final String challengerTeamName;
  final String challengedTeamId;
  final String challengedTeamName;
  final DateTime proposedDateUtc;
  final int proposedDurationMinutes;
  final String? proposedVenueName;
  final ChallengeStatus status;
  final DateTime createdAtUtc;

  factory GlobalChallengeModel.fromJson(Map<String, dynamic> json) =>
      _$GlobalChallengeModelFromJson(json);

  Map<String, dynamic> toJson() => _$GlobalChallengeModelToJson(this);
}

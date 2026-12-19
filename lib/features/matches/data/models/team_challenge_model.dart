import 'package:json_annotation/json_annotation.dart';

import 'external_venue_model.dart';

part 'team_challenge_model.g.dart';

enum ChallengeStatus {
  @JsonValue(1)
  pending,
  @JsonValue(2)
  counterProposed,
  @JsonValue(3)
  accepted,
  @JsonValue(4)
  declined,
  @JsonValue(5)
  cancelled,
  @JsonValue(6)
  expired,
}

extension ChallengeStatusApiValue on ChallengeStatus {
  int get apiValue => index + 1;
}

@JsonSerializable()
class TeamChallengeModel {
  const TeamChallengeModel({
    required this.id,
    required this.challengerTeamId,
    this.challengerTeamName,
    required this.challengedTeamId,
    this.challengedTeamName,
    required this.proposedDateUtc,
    required this.proposedDurationMinutes,
    this.proposedVenueId,
    this.proposedVenueName,
    this.proposedExternalVenue,
    this.notes,
    required this.status,
    required this.currentTurnTeamId,
    required this.isMyTurn,
    this.declinedReason,
    this.matchId,
    this.isPitchBooked = false,
  });

  final String id;
  final String challengerTeamId;
  final String? challengerTeamName;
  final String challengedTeamId;
  final String? challengedTeamName;
  final DateTime proposedDateUtc;
  final int proposedDurationMinutes;
  final String? proposedVenueId;
  final String? proposedVenueName;
  final ExternalVenueModel? proposedExternalVenue;
  final String? notes;
  final ChallengeStatus status;
  final String currentTurnTeamId;
  final bool isMyTurn;
  final String? declinedReason;
  final String? matchId;

  @JsonKey(defaultValue: false)
  final bool isPitchBooked;

  bool get isOpen =>
      status == ChallengeStatus.pending ||
      status == ChallengeStatus.counterProposed;

  String get waitingTeamName =>
      (currentTurnTeamId == challengerTeamId
          ? challengerTeamName
          : challengedTeamName) ??
      '';

  factory TeamChallengeModel.fromJson(Map<String, dynamic> json) =>
      _$TeamChallengeModelFromJson(json);

  Map<String, dynamic> toJson() => _$TeamChallengeModelToJson(this);
}

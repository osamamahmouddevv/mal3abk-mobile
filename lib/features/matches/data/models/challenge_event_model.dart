class ChallengeEventModel {
  const ChallengeEventModel({
    required this.id,
    required this.eventType,
    this.actorTeamId,
    this.actorTeamName,
    this.proposedDateUtc,
    this.reason,
    required this.occurredAtUtc,
  });

  final String id;
  final String eventType;
  final String? actorTeamId;
  final String? actorTeamName;
  final DateTime? proposedDateUtc;
  final String? reason;
  final DateTime occurredAtUtc;

  factory ChallengeEventModel.fromJson(Map<String, dynamic> json) =>
      ChallengeEventModel(
        id: json['id'] as String,
        eventType: json['eventType'] as String,
        actorTeamId: json['actorTeamId'] as String?,
        actorTeamName: json['actorTeamName'] as String?,
        proposedDateUtc: json['proposedDateUtc'] == null
            ? null
            : DateTime.parse(json['proposedDateUtc'] as String),
        reason: json['reason'] as String?,
        occurredAtUtc: DateTime.parse(json['occurredAtUtc'] as String),
      );
}

import 'package:json_annotation/json_annotation.dart';

import 'external_venue_model.dart';

part 'send_challenge_request_body.g.dart';

@JsonSerializable(includeIfNull: false)
class SendChallengeRequestBody {
  const SendChallengeRequestBody({
    required this.challengerTeamId,
    required this.challengedTeamId,
    required this.proposedDateUtc,
    required this.durationMinutes,
    this.proposedVenueId,
    this.proposedVenueName,
    this.externalVenue,
    this.notes,
  });

  final String challengerTeamId;
  final String challengedTeamId;
  final DateTime proposedDateUtc;
  final int durationMinutes;
  final String? proposedVenueId;
  final String? proposedVenueName;
  final ExternalVenueModel? externalVenue;
  final String? notes;

  factory SendChallengeRequestBody.fromJson(Map<String, dynamic> json) =>
      _$SendChallengeRequestBodyFromJson(json);

  Map<String, dynamic> toJson() => _$SendChallengeRequestBodyToJson(this);
}

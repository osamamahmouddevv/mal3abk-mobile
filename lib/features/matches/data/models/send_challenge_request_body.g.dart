// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_challenge_request_body.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendChallengeRequestBody _$SendChallengeRequestBodyFromJson(
  Map<String, dynamic> json,
) => SendChallengeRequestBody(
  challengerTeamId: json['challengerTeamId'] as String,
  challengedTeamId: json['challengedTeamId'] as String,
  proposedDateUtc: DateTime.parse(json['proposedDateUtc'] as String),
  durationMinutes: (json['durationMinutes'] as num).toInt(),
  proposedVenueId: json['proposedVenueId'] as String?,
  proposedVenueName: json['proposedVenueName'] as String?,
  externalVenue: json['externalVenue'] == null
      ? null
      : ExternalVenueModel.fromJson(
          json['externalVenue'] as Map<String, dynamic>,
        ),
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$SendChallengeRequestBodyToJson(
  SendChallengeRequestBody instance,
) => <String, dynamic>{
  'challengerTeamId': instance.challengerTeamId,
  'challengedTeamId': instance.challengedTeamId,
  'proposedDateUtc': instance.proposedDateUtc.toIso8601String(),
  'durationMinutes': instance.durationMinutes,
  'proposedVenueId': ?instance.proposedVenueId,
  'proposedVenueName': ?instance.proposedVenueName,
  'externalVenue': ?instance.externalVenue,
  'notes': ?instance.notes,
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'match_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MatchModel _$MatchModelFromJson(Map<String, dynamic> json) => MatchModel(
  id: json['id'] as String,
  challengeId: json['challengeId'] as String?,
  homeTeamId: json['homeTeamId'] as String,
  homeTeamName: json['homeTeamName'] as String,
  awayTeamId: json['awayTeamId'] as String,
  awayTeamName: json['awayTeamName'] as String,
  pitchId: json['pitchId'] as String?,
  venueId: json['venueId'] as String?,
  venueName: json['venueName'] as String?,
  scheduledStartUtc: DateTime.parse(json['scheduledStartUtc'] as String),
  scheduledEndUtc: DateTime.parse(json['scheduledEndUtc'] as String),
  durationMinutes: (json['durationMinutes'] as num).toInt(),
  bookingId: json['bookingId'] as String?,
  bookingReceipt: json['bookingReceipt'] == null
      ? null
      : MatchBookingReceiptModel.fromJson(
          json['bookingReceipt'] as Map<String, dynamic>,
        ),
  status: json['status'] as String,
  outcome: json['outcome'] as String,
  homeScore: (json['homeScore'] as num?)?.toInt(),
  awayScore: (json['awayScore'] as num?)?.toInt(),
  resultStatus: json['resultStatus'] as String,
  resultSubmittedByTeamId: json['resultSubmittedByTeamId'] as String?,
  disputeReason: json['disputeReason'] as String?,
  notes: json['notes'] as String?,
  isExternalVenue: json['isExternalVenue'] as bool? ?? false,
  externalVenue: json['externalVenue'] == null
      ? null
      : ExternalVenueModel.fromJson(
          json['externalVenue'] as Map<String, dynamic>,
        ),
  venueBookingStatus: json['venueBookingStatus'] as String? ?? 'NotRequired',
  venueBookedByTeamId: json['venueBookedByTeamId'] as String?,
  venueBookedAtUtc: json['venueBookedAtUtc'] == null
      ? null
      : DateTime.parse(json['venueBookedAtUtc'] as String),
  cancellationKind: json['cancellationKind'] as String? ?? 'None',
  cancellationReason: json['cancellationReason'] as String?,
  cancelledByTeamId: json['cancelledByTeamId'] as String?,
  bookingDeadlineUtc: json['bookingDeadlineUtc'] == null
      ? null
      : DateTime.parse(json['bookingDeadlineUtc'] as String),
  slotTakenAtUtc: json['slotTakenAtUtc'] == null
      ? null
      : DateTime.parse(json['slotTakenAtUtc'] as String),
);

Map<String, dynamic> _$MatchModelToJson(MatchModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'challengeId': instance.challengeId,
      'homeTeamId': instance.homeTeamId,
      'homeTeamName': instance.homeTeamName,
      'awayTeamId': instance.awayTeamId,
      'awayTeamName': instance.awayTeamName,
      'pitchId': instance.pitchId,
      'venueId': instance.venueId,
      'venueName': instance.venueName,
      'scheduledStartUtc': instance.scheduledStartUtc.toIso8601String(),
      'scheduledEndUtc': instance.scheduledEndUtc.toIso8601String(),
      'durationMinutes': instance.durationMinutes,
      'bookingId': instance.bookingId,
      'bookingReceipt': instance.bookingReceipt,
      'status': instance.status,
      'outcome': instance.outcome,
      'homeScore': instance.homeScore,
      'awayScore': instance.awayScore,
      'resultStatus': instance.resultStatus,
      'resultSubmittedByTeamId': instance.resultSubmittedByTeamId,
      'disputeReason': instance.disputeReason,
      'notes': instance.notes,
      'isExternalVenue': instance.isExternalVenue,
      'externalVenue': instance.externalVenue,
      'venueBookingStatus': instance.venueBookingStatus,
      'venueBookedByTeamId': instance.venueBookedByTeamId,
      'venueBookedAtUtc': instance.venueBookedAtUtc?.toIso8601String(),
      'cancellationKind': instance.cancellationKind,
      'cancellationReason': instance.cancellationReason,
      'cancelledByTeamId': instance.cancelledByTeamId,
      'bookingDeadlineUtc': instance.bookingDeadlineUtc?.toIso8601String(),
      'slotTakenAtUtc': instance.slotTakenAtUtc?.toIso8601String(),
    };

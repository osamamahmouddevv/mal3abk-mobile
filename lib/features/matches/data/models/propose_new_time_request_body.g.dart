// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'propose_new_time_request_body.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProposeNewTimeRequestBody _$ProposeNewTimeRequestBodyFromJson(
  Map<String, dynamic> json,
) => ProposeNewTimeRequestBody(
  newStartUtc: DateTime.parse(json['newStartUtc'] as String),
  durationMinutes: (json['durationMinutes'] as num?)?.toInt(),
  pitchId: json['pitchId'] as String?,
);

Map<String, dynamic> _$ProposeNewTimeRequestBodyToJson(
  ProposeNewTimeRequestBody instance,
) => <String, dynamic>{
  'newStartUtc': instance.newStartUtc.toIso8601String(),
  'durationMinutes': ?instance.durationMinutes,
  'pitchId': ?instance.pitchId,
};

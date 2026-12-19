// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'captaincy_offer_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CaptaincyOfferModel _$CaptaincyOfferModelFromJson(Map<String, dynamic> json) =>
    CaptaincyOfferModel(
      id: json['id'] as String,
      teamId: json['teamId'] as String,
      fromPlayerId: json['fromPlayerId'] as String,
      toPlayerId: json['toPlayerId'] as String,
      status: (json['status'] as num).toInt(),
      expiresAtUtc: DateTime.parse(json['expiresAtUtc'] as String),
      createdAtUtc: DateTime.parse(json['createdAtUtc'] as String),
    );

Map<String, dynamic> _$CaptaincyOfferModelToJson(
  CaptaincyOfferModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'teamId': instance.teamId,
  'fromPlayerId': instance.fromPlayerId,
  'toPlayerId': instance.toPlayerId,
  'status': instance.status,
  'expiresAtUtc': instance.expiresAtUtc.toIso8601String(),
  'createdAtUtc': instance.createdAtUtc.toIso8601String(),
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player_search_result_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlayerSearchResultModel _$PlayerSearchResultModelFromJson(
  Map<String, dynamic> json,
) => PlayerSearchResultModel(
  id: json['id'] as String,
  fullName: json['fullName'] as String,
  avatarUrl: json['avatarUrl'] as String?,
  city: json['city'] as String?,
);

Map<String, dynamic> _$PlayerSearchResultModelToJson(
  PlayerSearchResultModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'fullName': instance.fullName,
  'avatarUrl': instance.avatarUrl,
  'city': instance.city,
};

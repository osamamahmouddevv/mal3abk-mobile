// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'external_venue_suggestion_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExternalVenueSuggestionModel _$ExternalVenueSuggestionModelFromJson(
  Map<String, dynamic> json,
) => ExternalVenueSuggestionModel(
  name: json['name'] as String,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  phoneNumber: json['phoneNumber'] as String,
  timesPlayed: (json['timesPlayed'] as num).toInt(),
  distanceKm: (json['distanceKm'] as num?)?.toDouble(),
);

Map<String, dynamic> _$ExternalVenueSuggestionModelToJson(
  ExternalVenueSuggestionModel instance,
) => <String, dynamic>{
  'name': instance.name,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'phoneNumber': instance.phoneNumber,
  'timesPlayed': instance.timesPlayed,
  'distanceKm': instance.distanceKm,
};

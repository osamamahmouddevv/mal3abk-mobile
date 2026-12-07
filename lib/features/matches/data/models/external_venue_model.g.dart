// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'external_venue_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExternalVenueModel _$ExternalVenueModelFromJson(Map<String, dynamic> json) =>
    ExternalVenueModel(
      name: json['name'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      phoneNumber: json['phoneNumber'] as String,
    );

Map<String, dynamic> _$ExternalVenueModelToJson(ExternalVenueModel instance) =>
    <String, dynamic>{
      'name': instance.name,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'phoneNumber': instance.phoneNumber,
    };

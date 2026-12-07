import 'package:json_annotation/json_annotation.dart';

import 'external_venue_model.dart';

part 'external_venue_suggestion_model.g.dart';

/// A pitch outside Mal3abk that other teams agreed to play at.
@JsonSerializable()
class ExternalVenueSuggestionModel {
  const ExternalVenueSuggestionModel({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.phoneNumber,
    required this.timesPlayed,
    this.distanceKm,
  });

  final String name;
  final double latitude;
  final double longitude;
  final String phoneNumber;
  final int timesPlayed;
  final double? distanceKm;

  ExternalVenueModel get venue => ExternalVenueModel(
    name: name,
    latitude: latitude,
    longitude: longitude,
    phoneNumber: phoneNumber,
  );

  factory ExternalVenueSuggestionModel.fromJson(Map<String, dynamic> json) =>
      _$ExternalVenueSuggestionModelFromJson(json);

  Map<String, dynamic> toJson() => _$ExternalVenueSuggestionModelToJson(this);
}

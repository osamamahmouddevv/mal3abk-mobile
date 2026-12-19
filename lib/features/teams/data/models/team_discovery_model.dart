import 'package:json_annotation/json_annotation.dart';

part 'team_discovery_model.g.dart';

@JsonSerializable()
class TeamDiscoveryModel {
  const TeamDiscoveryModel({
    required this.id,
    required this.name,
    this.description,
    this.logoUrl,
    this.teamColor,
    required this.city,
    required this.governorate,
    this.district,
    this.minPreferredAge,
    this.maxPreferredAge,
    required this.rating,
    required this.memberCount,
    required this.matchesPlayed,
    required this.isRecruiting,
    required this.isOpenForChallenges,
    required this.canBeChallenged,
    this.lastFiveResults = const [],
  });

  final String id;
  final String name;
  final String? description;
  final String? logoUrl;
  final String? teamColor;
  final String city;
  final String governorate;
  final String? district;
  final int? minPreferredAge;
  final int? maxPreferredAge;
  final double rating;
  final int memberCount;
  final int matchesPlayed;
  final bool isRecruiting;
  final bool isOpenForChallenges;
  final bool canBeChallenged;
  final List<String> lastFiveResults;

  factory TeamDiscoveryModel.fromJson(Map<String, dynamic> json) {
    final generated = _$TeamDiscoveryModelFromJson(json);
    return TeamDiscoveryModel(
      id: generated.id,
      name: generated.name,
      description: generated.description,
      logoUrl: generated.logoUrl,
      teamColor: generated.teamColor,
      city: generated.city,
      governorate: generated.governorate,
      district: generated.district,
      minPreferredAge: generated.minPreferredAge,
      maxPreferredAge: generated.maxPreferredAge,
      rating: generated.rating,
      memberCount: generated.memberCount,
      matchesPlayed: generated.matchesPlayed,
      isRecruiting: generated.isRecruiting,
      isOpenForChallenges: generated.isOpenForChallenges,
      canBeChallenged: generated.canBeChallenged,
      lastFiveResults:
          (json['lastFiveResults'] as List<dynamic>?)
              ?.whereType<String>()
              .toList(growable: false) ??
          const [],
    );
  }

  Map<String, dynamic> toJson() => {
    ..._$TeamDiscoveryModelToJson(this),
    'lastFiveResults': lastFiveResults,
  };
}

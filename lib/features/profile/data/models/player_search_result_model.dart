import 'package:json_annotation/json_annotation.dart';

part 'player_search_result_model.g.dart';

@JsonSerializable()
class PlayerSearchResultModel {
  const PlayerSearchResultModel({
    required this.id,
    required this.fullName,
    this.avatarUrl,
    this.city,
  });

  final String id;
  final String fullName;
  final String? avatarUrl;
  final String? city;

  factory PlayerSearchResultModel.fromJson(Map<String, dynamic> json) =>
      _$PlayerSearchResultModelFromJson(json);

  Map<String, dynamic> toJson() => _$PlayerSearchResultModelToJson(this);
}

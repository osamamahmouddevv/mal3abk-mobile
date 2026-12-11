import 'package:json_annotation/json_annotation.dart';

import 'global_challenge_model.dart';

part 'global_challenges_page_model.g.dart';

@JsonSerializable()
class GlobalChallengesPageModel {
  const GlobalChallengesPageModel({
    this.items = const [],
    required this.totalCount,
    required this.page,
    required this.pageSize,
  });

  final List<GlobalChallengeModel> items;
  final int totalCount;
  final int page;
  final int pageSize;

  bool get hasMore => page * pageSize < totalCount;

  factory GlobalChallengesPageModel.fromJson(Map<String, dynamic> json) =>
      _$GlobalChallengesPageModelFromJson(json);

  Map<String, dynamic> toJson() => _$GlobalChallengesPageModelToJson(this);
}

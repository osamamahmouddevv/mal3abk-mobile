// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'global_challenges_page_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GlobalChallengesPageModel _$GlobalChallengesPageModelFromJson(
  Map<String, dynamic> json,
) => GlobalChallengesPageModel(
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => GlobalChallengeModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  totalCount: (json['totalCount'] as num).toInt(),
  page: (json['page'] as num).toInt(),
  pageSize: (json['pageSize'] as num).toInt(),
);

Map<String, dynamic> _$GlobalChallengesPageModelToJson(
  GlobalChallengesPageModel instance,
) => <String, dynamic>{
  'items': instance.items,
  'totalCount': instance.totalCount,
  'page': instance.page,
  'pageSize': instance.pageSize,
};

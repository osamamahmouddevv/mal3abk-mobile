import 'package:json_annotation/json_annotation.dart';

part 'captaincy_offer_model.g.dart';

@JsonSerializable()
class CaptaincyOfferModel {
  const CaptaincyOfferModel({
    required this.id,
    required this.teamId,
    required this.fromPlayerId,
    required this.toPlayerId,
    required this.status,
    required this.expiresAtUtc,
    required this.createdAtUtc,
  });

  final String id;
  final String teamId;
  final String fromPlayerId;
  final String toPlayerId;
  final int status;
  final DateTime expiresAtUtc;
  final DateTime createdAtUtc;

  bool get isPending => status == 1;

  factory CaptaincyOfferModel.fromJson(Map<String, dynamic> json) =>
      _$CaptaincyOfferModelFromJson(json);

  Map<String, dynamic> toJson() => _$CaptaincyOfferModelToJson(this);
}

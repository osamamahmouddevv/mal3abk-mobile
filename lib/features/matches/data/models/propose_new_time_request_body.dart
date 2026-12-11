import 'package:json_annotation/json_annotation.dart';

part 'propose_new_time_request_body.g.dart';

/// Another hour at the same venue, after the match's hour was booked by
/// someone else.
@JsonSerializable(includeIfNull: false)
class ProposeNewTimeRequestBody {
  const ProposeNewTimeRequestBody({
    required this.newStartUtc,
    this.durationMinutes,
    this.pitchId,
  });

  final DateTime newStartUtc;
  final int? durationMinutes;
  final String? pitchId;

  factory ProposeNewTimeRequestBody.fromJson(Map<String, dynamic> json) =>
      _$ProposeNewTimeRequestBodyFromJson(json);

  Map<String, dynamic> toJson() => _$ProposeNewTimeRequestBodyToJson(this);
}

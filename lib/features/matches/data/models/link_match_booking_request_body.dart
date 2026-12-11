import 'package:json_annotation/json_annotation.dart';

part 'link_match_booking_request_body.g.dart';

@JsonSerializable()
class LinkMatchBookingRequestBody {
  const LinkMatchBookingRequestBody({required this.bookingId});

  final String bookingId;

  factory LinkMatchBookingRequestBody.fromJson(Map<String, dynamic> json) =>
      _$LinkMatchBookingRequestBodyFromJson(json);

  Map<String, dynamic> toJson() => _$LinkMatchBookingRequestBodyToJson(this);
}

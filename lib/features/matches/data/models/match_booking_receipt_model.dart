import 'package:json_annotation/json_annotation.dart';

part 'match_booking_receipt_model.g.dart';

@JsonSerializable()
class MatchBookingReceiptModel {
  const MatchBookingReceiptModel({
    required this.bookingId,
    required this.bookingReference,
    required this.status,
    required this.depositAmount,
    required this.onlinePaidAmount,
    required this.currency,
    required this.isDepositPaid,
    this.paidAtUtc,
  });

  final String bookingId;
  final String bookingReference;
  final String status;
  final double depositAmount;
  final double onlinePaidAmount;
  final String currency;
  final bool isDepositPaid;
  final DateTime? paidAtUtc;

  factory MatchBookingReceiptModel.fromJson(Map<String, dynamic> json) =>
      _$MatchBookingReceiptModelFromJson(json);

  Map<String, dynamic> toJson() => _$MatchBookingReceiptModelToJson(this);
}

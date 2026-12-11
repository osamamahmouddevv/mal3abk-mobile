// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'match_booking_receipt_model.dart';

// ***************************************************************************
// JsonSerializableGenerator
// ***************************************************************************

MatchBookingReceiptModel _$MatchBookingReceiptModelFromJson(
  Map<String, dynamic> json,
) => MatchBookingReceiptModel(
  bookingId: json['bookingId'] as String,
  bookingReference: json['bookingReference'] as String,
  status: json['status'] as String,
  depositAmount: (json['depositAmount'] as num).toDouble(),
  onlinePaidAmount: (json['onlinePaidAmount'] as num).toDouble(),
  currency: json['currency'] as String,
  isDepositPaid: json['isDepositPaid'] as bool,
  paidAtUtc: json['paidAtUtc'] == null
      ? null
      : DateTime.parse(json['paidAtUtc'] as String),
);

Map<String, dynamic> _$MatchBookingReceiptModelToJson(
  MatchBookingReceiptModel instance,
) => <String, dynamic>{
  'bookingId': instance.bookingId,
  'bookingReference': instance.bookingReference,
  'status': instance.status,
  'depositAmount': instance.depositAmount,
  'onlinePaidAmount': instance.onlinePaidAmount,
  'currency': instance.currency,
  'isDepositPaid': instance.isDepositPaid,
  'paidAtUtc': instance.paidAtUtc?.toIso8601String(),
};

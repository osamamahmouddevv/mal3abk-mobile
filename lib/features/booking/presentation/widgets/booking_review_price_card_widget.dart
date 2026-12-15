import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../data/models/booking_quote_response_model.dart';
import 'booking_detail_row_widget.dart';

class BookingReviewPriceCardWidget extends StatelessWidget {
  const BookingReviewPriceCardWidget({required this.quote, super.key});

  final BookingQuoteResponseModel quote;

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode;
    final payNow = quote.onlineDepositAmount > 0
        ? quote.onlineDepositAmount
        : quote.deposit;
    final payAtVenue = quote.venuePayAmount > 0
        ? quote.venuePayAmount
        : quote.remainingBalance;

    String egp(double value) => 'common.price_egp'.tr(
      context: context,
      args: [value.round().toLocalizedDigits(lang)],
    );

    return CustomCardWidget(
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'booking.review.price_summary'.tr(context: context),
            style: AppTextStyles.font16Bold,
          ),
          hSpace(14),
          BookingDetailRowWidget(
            label: 'booking.review.pitch_price'.tr(context: context),
            value: egp(quote.subtotal),
          ),
          if (quote.discount > 0)
            BookingDetailRowWidget(
              label: 'booking.review.discount'.tr(context: context),
              value: '− ${egp(quote.discount)}',
            ),
          BookingDetailRowWidget(
            label: 'booking.review.deposit'.tr(context: context),
            value: egp(payNow),
          ),
          BookingDetailRowWidget(
            label: 'booking.review.cash_at_venue'.tr(context: context),
            value: egp(payAtVenue),
          ),
          hSpace(8),
          Container(height: 1.h, color: AppColors.border),
          hSpace(8),
          BookingDetailRowWidget(
            label: 'booking.review.total'.tr(context: context),
            value: egp(quote.total),
            isBold: true,
          ),
          hSpace(8),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: AppColors.goldLight,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'booking.review.pay_online_now'.tr(context: context),
                    style: AppTextStyles.font14SemiBold.copyWith(
                      color: AppColors.goldDark,
                    ),
                  ),
                ),
                Text(
                  egp(payNow),
                  style: AppTextStyles.font16Bold.copyWith(
                    color: AppColors.goldDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

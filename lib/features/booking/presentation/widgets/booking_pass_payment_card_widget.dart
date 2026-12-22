import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../data/models/player_booking_detail_model.dart';
import '../../data/models/booking_status.dart';
import 'booking_detail_row_widget.dart';
import '../../../../core/styles/app_icons.dart';

class BookingPassPaymentCardWidget extends StatelessWidget {
  const BookingPassPaymentCardWidget({
    required this.booking,
    this.onViewReceipt,
    super.key,
  });

  final PlayerBookingDetailModel booking;
  final VoidCallback? onViewReceipt;

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode;
    String egp(double value) => 'common.price_egp'.tr(
      context: context,
      args: [value.round().toLocalizedDigits(lang)],
    );
    String t(String key) => 'booking.details.$key'.tr(context: context);

    return CustomCardWidget(
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t('payment'), style: AppTextStyles.font15Bold),
          hSpace(10),
          BookingDetailRowWidget(
            label: t('total_at_booking'),
            value: egp(booking.totalPrice),
          ),
          if (booking.status == BookingStatus.rejected) ...[
            BookingDetailRowWidget(
              label: t('deposit_required'),
              value: egp(booking.depositAmount),
            ),
            BookingDetailRowWidget(
              label: t('paid_to_date'),
              value: egp(booking.onlinePaidAmount),
              isBold: true,
            ),
          ] else ...[
            BookingDetailRowWidget(
              label: t('deposit'),
              value: egp(booking.depositAmount),
              valueTrailing: booking.status.hasPass
                  ? Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.successLight,
                        borderRadius: BorderRadius.circular(99.r),
                      ),
                      child: Text(
                        t('deposit_approved'),
                        style: AppTextStyles.font11Bold.copyWith(
                          color: AppColors.successText,
                        ),
                      ),
                    )
                  : null,
            ),
            BookingDetailRowWidget(
              label: t('pay_at_venue'),
              value: egp(
                booking.venuePayAmount > 0
                    ? booking.venuePayAmount
                    : booking.totalPrice - booking.depositAmount,
              ),
              isBold: true,
            ),
          ],
          if (booking.proofs.isNotEmpty && onViewReceipt != null) ...[
            hSpace(10),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: onViewReceipt,
                icon: Icon(AppIcons.openInNewRounded, size: 16.r),
                label: Text(
                  'booking.details.view_receipt'.tr(context: context),
                  style: AppTextStyles.font13SemiBold.copyWith(
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

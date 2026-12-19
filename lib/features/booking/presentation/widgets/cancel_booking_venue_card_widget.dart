import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_shadows.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../data/models/player_booking_detail_model.dart';

class CancelBookingVenueCardWidget extends StatelessWidget {
  const CancelBookingVenueCardWidget({required this.booking, super.key});

  final PlayerBookingDetailModel booking;

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode;
    final start = booking.startAt;
    final slot =
        '${CairoTime.dayAndTime(start, lang)} – ${CairoTime.time(booking.endAt, lang)}';
    final venueName =
        booking.venue?.name ??
        'booking.cancel.venue_fallback'.tr(context: context);
    final pitchName =
        booking.pitchName ??
        'booking.cancel.pitch_fallback'.tr(context: context);

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '$venueName — $pitchName',
            textAlign: TextAlign.right,
            style: AppTextStyles.font16Bold,
          ),
          hSpace(6),
          Text(
            slot,
            textAlign: TextAlign.right,
            style: AppTextStyles.font14Regular.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          hSpace(4),
          Text(
            booking.reference,
            textAlign: TextAlign.right,
            style: AppTextStyles.font12Regular.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

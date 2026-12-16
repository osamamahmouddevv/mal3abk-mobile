import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../explore/data/models/venue_availability_model.dart';
import 'booking_detail_row_widget.dart';

class BookingReviewPitchCardWidget extends StatelessWidget {
  const BookingReviewPitchCardWidget({
    required this.pitch,
    required this.slot,
    required this.bookingForTeam,
    super.key,
  });

  final PitchSlotsModel? pitch;
  final SlotModel? slot;
  final bool bookingForTeam;

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode;
    final start = slot == null ? null : CairoTime.parseUtc(slot!.startUtc);
    final end = slot == null ? null : CairoTime.parseUtc(slot!.endUtc);

    return CustomCardWidget(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(pitch?.name ?? '', style: AppTextStyles.font16Bold),
          if (bookingForTeam) ...[
            hSpace(6),
            Text(
              'booking.team_booking_context'.tr(context: context),
              style: AppTextStyles.font12Regular,
            ),
          ],
          hSpace(12),
          if (start != null && end != null)
            BookingDetailRowWidget(
              label: 'booking.review.when'.tr(context: context),
              value:
                  '${CairoTime.dayAndTime(start, lang)} – ${CairoTime.time(end, lang)}',
            ),
          if (pitch != null)
            BookingDetailRowWidget(
              label: 'booking.review.duration'.tr(context: context),
              value: 'matches.minutes'.tr(
                context: context,
                args: [
                  end!.difference(start!).inMinutes.toLocalizedDigits(lang),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/fade_slide_in_widget.dart';
import '../../data/models/create_booking_response_model.dart';
import 'deposit_methods_bloc_builder.dart';
import 'deposit_step_widget.dart';
import 'deposit_summary_card_widget.dart';
import 'hold_timer_banner_widget.dart';

class DepositInstructionsBodyWidget extends StatelessWidget {
  const DepositInstructionsBodyWidget({required this.booking, super.key});

  final CreateBookingResponseModel booking;

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode;
    final start = CairoTime.parseUtc(booking.startUtc);
    final end = CairoTime.parseUtc(booking.endUtc);

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.all(16.r),
      children: [
        FadeSlideInWidget(
          child: HoldTimerBannerWidget(
            expiresAtUtc: CairoTime.parseUtc(booking.holdExpiresAtUtc),
            totalDuration: Duration(minutes: booking.holdDurationMinutes),
          ),
        ),
        hSpace(12),
        FadeSlideInWidget(
          index: 1,
          child: DepositSummaryCardWidget(
            bookingReference: booking.bookingReference,
            pitchName: booking.pitchName,
            slotLabel:
                '${CairoTime.dayAndTime(start, lang)} – ${CairoTime.time(end, lang)}',
            totalPrice: booking.totalPrice,
            depositAmount: booking.depositAmount,
            venuePayAmount: booking.venuePayAmount,
          ),
        ),
        hSpace(12),
        FadeSlideInWidget(
          index: 2,
          child: DepositMethodsBlocBuilder(
            bookingId: booking.bookingId,
            bookingReference: booking.bookingReference,
          ),
        ),
        hSpace(12),
        FadeSlideInWidget(
          index: 3,
          child: Text(
            'booking.deposit.steps'.tr(context: context),
            style: AppTextStyles.font15Bold,
          ),
        ),
        hSpace(14),
        for (final (index, key) in const [
          'step1',
          'step2',
          'step3',
        ].indexed) ...[
          FadeSlideInWidget(
            index: 4 + index,
            child: DepositStepWidget(
              number: (index + 1).toLocalizedDigits(lang),
              text: 'booking.deposit.$key'.tr(context: context),
            ),
          ),
          hSpace(10),
        ],
      ],
    );
  }
}

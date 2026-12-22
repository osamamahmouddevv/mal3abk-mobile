import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../explore/presentation/screens/pitch_and_time_screen.dart';
import '../../data/models/match_details_model.dart';
import '../../data/models/match_model.dart';
import '../../../../core/styles/app_icons.dart';

class MatchBookingActionWidget extends StatelessWidget {
  const MatchBookingActionWidget({required this.details, super.key});

  final MatchDetailsModel details;

  @override
  Widget build(BuildContext context) {
    final match = details.match;
    final bookingId = match.bookingId;
    final venueId = match.venueId;
    final teamId = details.myTeam?.id;
    final hasBooking = bookingId != null && bookingId.isNotEmpty;
    final canBook =
        !hasBooking &&
        venueId != null &&
        venueId.isNotEmpty &&
        teamId != null &&
        details.canLead &&
        match.status == MatchModel.scheduled;

    if (!hasBooking && !canBook && (venueId == null || venueId.isEmpty)) {
      return const SizedBox.shrink();
    }

    if (hasBooking) {
      final receipt = match.bookingReceipt;
      final receiptMessage = switch (receipt?.status) {
        'ProofSubmitted' ||
        'UnderReview' => 'matches.match.booking_receipt_review',
        'PendingDeposit' => 'matches.match.booking_receipt_pending',
        _ =>
          receipt?.isDepositPaid == true
              ? 'matches.match.booking_receipt_paid'
              : 'matches.match.booking_confirmed',
      };
      final paidAmount = receipt?.onlinePaidAmount ?? 0;
      return CustomCardWidget(
        borderColor: receipt?.isDepositPaid == true
            ? AppColors.successBorder
            : AppColors.goldBorder,
        backgroundColor: receipt?.isDepositPaid == true
            ? AppColors.successLight
            : AppColors.goldLight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  receipt?.isDepositPaid == true
                      ? AppIcons.checkCircleRounded
                      : AppIcons.receiptLongRounded,
                  color: receipt?.isDepositPaid == true
                      ? AppColors.successGreen
                      : AppColors.goldDark,
                  size: 24.r,
                ),
                hSpace(10),
                Expanded(
                  child: Text(
                    'matches.match.booking_receipt_title'.tr(context: context),
                    style: AppTextStyles.font14SemiBold,
                  ),
                ),
                CustomButton(
                  text: 'matches.match.view_booking'.tr(context: context),
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.bookingDetails, arguments: bookingId),
                  type: CustomButtonType.outline,
                  height: 42.h,
                  borderRadius: 12,
                  textStyle: AppTextStyles.font12SemiBold,
                ),
              ],
            ),
            vSpace(10),
            Text(
              'matches.match.booking_reference'.tr(
                context: context,
                args: [receipt?.bookingReference ?? bookingId],
              ),
            ),
            vSpace(4),
            Text(receiptMessage.tr(context: context)),
            if (paidAmount > 0) ...[
              vSpace(4),
              Text(
                'matches.match.booking_receipt_amount'.tr(
                  context: context,
                  args: [
                    'common.price_egp'.tr(
                      context: context,
                      args: [paidAmount.round().toString()],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    }

    if (!canBook) {
      return CustomCardWidget(
        borderColor: AppColors.goldBorder,
        backgroundColor: AppColors.goldLight,
        child: Row(
          children: [
            Icon(
              AppIcons.scheduleRounded,
              color: AppColors.goldDark,
              size: 24.r,
            ),
            hSpace(10),
            Expanded(
              child: Text(
                'matches.match.booking_waiting'.tr(context: context),
                style: AppTextStyles.font13Regular,
              ),
            ),
          ],
        ),
      );
    }

    final localMatchDate = CairoTime.fromUtc(match.scheduledStartUtc);
    final matchDay = DateTime(
      localMatchDate.year,
      localMatchDate.month,
      localMatchDate.day,
    );
    final dayIndex = matchDay.difference(CairoTime.today()).inDays.clamp(0, 30);

    return CustomCardWidget(
      borderColor: AppColors.goldBorder,
      backgroundColor: AppColors.goldLight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                AppIcons.sportsSoccerRounded,
                color: AppColors.goldDark,
                size: 24.r,
              ),
              hSpace(10),
              Expanded(
                child: Text(
                  'matches.match.booking_title'.tr(context: context),
                  style: AppTextStyles.font15Bold,
                ),
              ),
            ],
          ),
          vSpace(6),
          Text(
            'matches.match.booking_pending'.tr(context: context),
            style: AppTextStyles.font12Regular,
          ),
          vSpace(12),
          CustomButton(
            text: 'matches.match.book_venue'.tr(context: context),
            onTap: () => Navigator.of(context).pushNamed(
              AppRoutes.pitchAndTime,
              arguments: PitchAndTimeArgs(
                venueId: venueId,
                venueName: match.venueName ?? '',
                initialPitchId: match.pitchId,
                initialDayIndex: dayIndex.toInt(),
                initialStartUtc: match.scheduledStartUtc,
                matchId: match.id,
                teamId: teamId,
              ),
            ),
            height: 48.h,
            borderRadius: 14,
            type: CustomButtonType.primary,
            icon: Icon(AppIcons.arrowForwardRounded, size: 18.r),
          ),
        ],
      ),
    );
  }
}

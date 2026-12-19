import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_assets.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_shadows.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/bottom_action_bar_widget.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../explore/presentation/screens/pitch_and_time_screen.dart';
import '../../data/models/create_booking_response_model.dart';

class DepositInstructionsBottomBarWidget extends StatelessWidget {
  const DepositInstructionsBottomBarWidget({
    required this.booking,
    required this.isExpired,
    super.key,
  });

  final CreateBookingResponseModel booking;
  final bool isExpired;

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);

    return BottomActionBarWidget(
      child: isExpired
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomButton(
                  text: 'booking.deposit.choose_new_time'.tr(context: context),
                  type: CustomButtonType.secondary,
                  height: 56.h,
                  borderRadius: 16,
                  textStyle: AppTextStyles.font16Bold.copyWith(
                    color: AppColors.white,
                  ),
                  onTap: () => navigator.pushReplacementNamed(
                    AppRoutes.pitchAndTime,
                    arguments: PitchAndTimeArgs(
                      venueId: booking.venueId,
                      venueName: booking.venueName ?? '',
                      initialPitchId: booking.pitchId,
                    ),
                  ),
                ),
                hSpace(12),
                Text(
                  'booking.deposit.expired_paid_note'.tr(context: context),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.font12Regular,
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomButton(
                  text: 'booking.or_pay_manual'.tr(context: context),
                  height: 50.h,
                  borderRadius: 14,
                  boxShadow: AppShadows.redGlow,
                  icon: SvgPicture.asset(
                    AppAssets.icUploadWhite,
                    width: 18.r,
                    height: 18.r,
                  ),
                  textStyle: AppTextStyles.font15Bold.copyWith(
                    color: AppColors.white,
                  ),
                  onTap: () => navigator.pushReplacementNamed(
                    AppRoutes.uploadProof,
                    arguments: booking.bookingId,
                  ),
                ),
                hSpace(8),
                CustomButton(
                  text: 'booking.deposit.cancel_request'.tr(context: context),
                  type: CustomButtonType.ghost,
                  height: 44.h,
                  textStyle: AppTextStyles.font14SemiBold.copyWith(
                    color: AppColors.redText,
                  ),
                  onTap: () async {
                    final cancelled = await navigator.pushNamed(
                      AppRoutes.cancelBooking,
                      arguments: booking.bookingId,
                    );
                    if (cancelled == true) navigator.pop();
                  },
                ),
              ],
            ),
    );
  }
}

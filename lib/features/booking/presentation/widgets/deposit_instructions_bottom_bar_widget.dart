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

class DepositInstructionsBottomBarWidget extends StatelessWidget {
  const DepositInstructionsBottomBarWidget({
    required this.bookingId,
    required this.isExpired,
    super.key,
  });

  final String bookingId;
  final bool isExpired;

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);

    return BottomActionBarWidget(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomButton(
            text: isExpired
                ? 'booking.deposit.expired_cta'.tr(context: context)
                : 'booking.or_pay_manual'.tr(context: context),
            height: 50.h,
            borderRadius: 14,
            enabled: !isExpired,
            boxShadow: isExpired ? null : AppShadows.redGlow,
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
              arguments: bookingId,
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
                arguments: bookingId,
              );
              if (cancelled == true) navigator.pop();
            },
          ),
        ],
      ),
    );
  }
}

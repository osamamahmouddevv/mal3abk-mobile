import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_card_widget.dart';

class MatchPaymentWarningWidget extends StatelessWidget {
  const MatchPaymentWarningWidget({super.key});

  @override
  Widget build(BuildContext context) => CustomCardWidget(
    borderColor: AppColors.redBorder,
    backgroundColor: AppColors.redLight,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.gpp_maybe_rounded, color: AppColors.redText, size: 24.r),
        hSpace(10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'matches.match.payment_warning_title'.tr(context: context),
                style: AppTextStyles.font13Bold.copyWith(
                  color: AppColors.redDark,
                ),
              ),
              vSpace(4),
              Text(
                'matches.match.payment_warning'.tr(context: context),
                style: AppTextStyles.font12Regular.copyWith(
                  color: AppColors.redDark,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

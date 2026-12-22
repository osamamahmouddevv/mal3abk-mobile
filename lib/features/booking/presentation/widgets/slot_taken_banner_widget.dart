import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/styles/app_icons.dart';

class SlotTakenBannerWidget extends StatelessWidget {
  const SlotTakenBannerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(14.w, 12.h, 14.w, 12.h),
      decoration: BoxDecoration(
        color: AppColors.redLight,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.redBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(AppIcons.eventBusyRounded, color: AppColors.redText, size: 22.r),
          vSpace(10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'booking.slot_taken_title'.tr(context: context),
                  style: AppTextStyles.font14Bold.copyWith(
                    color: AppColors.redText,
                  ),
                ),
                hSpace(4),
                Text(
                  'booking.slot_taken_body'.tr(context: context),
                  style: AppTextStyles.font12Regular.copyWith(
                    color: AppColors.redText,
                    height: 1.45,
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

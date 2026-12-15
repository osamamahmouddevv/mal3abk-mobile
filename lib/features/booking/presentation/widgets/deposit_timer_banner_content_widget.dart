import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_assets.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';

class DepositTimerBannerContentWidget extends StatelessWidget {
  const DepositTimerBannerContentWidget({
    required this.remaining,
    required this.progress,
    required this.isExpired,
    required this.isCritical,
    super.key,
  });

  final String remaining;
  final double progress;
  final bool isExpired;
  final bool isCritical;

  @override
  Widget build(BuildContext context) {
    final isUrgent = isExpired || isCritical;
    final titleKey = isExpired
        ? 'booking.deposit.timer_expired_title'
        : isCritical
        ? 'booking.deposit.timer_critical_title'
        : 'booking.deposit.timer_title';
    final bodyKey = isExpired
        ? 'booking.deposit.timer_expired_body'
        : isCritical
        ? 'booking.deposit.timer_critical_body'
        : 'booking.deposit.timer_body';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 4.h),
          child: SvgPicture.asset(
            AppAssets.icClockGold,
            width: 22.r,
            height: 22.r,
          ),
        ),
        vSpace(12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titleKey.tr(
                  context: context,
                  args: isExpired ? const [] : [remaining],
                ),
                style: AppTextStyles.font15Bold.copyWith(
                  color: isUrgent ? AppColors.redText : AppColors.goldDark,
                ),
              ),
              hSpace(6),
              Text(
                bodyKey.tr(context: context),
                style: AppTextStyles.font13Regular.copyWith(
                  color: isUrgent ? AppColors.redText : AppColors.goldText,
                  height: 20 / 13,
                ),
              ),
              hSpace(10),
              ClipRRect(
                borderRadius: BorderRadius.circular(99.r),
                child: LinearProgressIndicator(
                  minHeight: 7.h,
                  value: progress,
                  backgroundColor: isUrgent
                      ? AppColors.redBorder
                      : AppColors.goldBorder,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isUrgent ? AppColors.redText : AppColors.goldDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

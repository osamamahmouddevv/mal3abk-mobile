import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import 'deposit_timer_banner_content_widget.dart';

class DepositTimerBannerWidget extends StatelessWidget {
  const DepositTimerBannerWidget({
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
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(16.w, 12.h, 16.w, 14.h),
      decoration: BoxDecoration(
        color: isExpired || isCritical
            ? AppColors.redLight
            : AppColors.goldLight,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: isExpired || isCritical
              ? AppColors.redBorder
              : AppColors.goldBorder,
        ),
      ),
      child: DepositTimerBannerContentWidget(
        remaining: remaining,
        progress: progress,
        isExpired: isExpired,
        isCritical: isCritical,
      ),
    );
  }
}

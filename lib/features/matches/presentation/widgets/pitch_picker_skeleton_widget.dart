import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/turf_shimmer_widget.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';

/// The pitch list while it loads, in the real tiles' shape: a section title,
/// then rows of an icon, a name line and a detail line.
class PitchPickerSkeletonWidget extends StatelessWidget {
  const PitchPickerSkeletonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final block = BoxDecoration(
      color: AppColors.lightSurface,
      borderRadius: BorderRadius.circular(8.r),
    );

    Widget title(double width) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(width: width, height: 16.h, decoration: block),
    );

    Widget tile(double nameWidth) => Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.borderCard),
      ),
      child: Row(
        children: [
          Container(
            width: 24.r,
            height: 24.r,
            decoration: const BoxDecoration(
              color: AppColors.lightSurface,
              shape: BoxShape.circle,
            ),
          ),
          vSpace(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(width: nameWidth, height: 14.h, decoration: block),
                hSpace(6),
                Container(width: 90.w, height: 11.h, decoration: block),
              ],
            ),
          ),
        ],
      ),
    );

    return TurfShimmerWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title(120.w),
          hSpace(10),
          tile(150.w),
          tile(120.w),
          tile(170.w),
          tile(135.w),
          hSpace(14),
          title(160.w),
          hSpace(10),
          tile(140.w),
          tile(160.w),
        ],
      ),
    );
  }
}

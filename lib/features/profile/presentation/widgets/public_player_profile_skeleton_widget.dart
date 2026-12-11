import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/widgets/custom_skeleton_widget.dart';

class PublicPlayerProfileSkeletonWidget extends StatelessWidget {
  const PublicPlayerProfileSkeletonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(16.w),
      children: [
        CustomCardWidget(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              Container(
                height: 112.h,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.brandNavy,
                              AppColors.brandPrimaryLight,
                            ],
                          ),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      top: 16.h,
                      start: 16.w,
                      child: CustomSkeletonWidget(
                        width: 64.w,
                        height: 24.h,
                        borderRadius: 999,
                        color: AppColors.white25,
                      ),
                    ),
                    Positioned(
                      bottom: -44.r,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: EdgeInsets.all(4.r),
                          decoration: const BoxDecoration(
                            color: AppColors.white,
                            shape: BoxShape.circle,
                          ),
                          child: CustomSkeletonWidget(
                            width: 84.r,
                            height: 84.r,
                            borderRadius: 42,
                            color: AppColors.lightSurfaceDeep,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(18.w, 52.h, 18.w, 20.h),
                child: Column(
                  children: [
                    CustomSkeletonWidget(
                      width: 170.w,
                      height: 22.h,
                      borderRadius: 8,
                    ),
                    vSpace(10),
                    CustomSkeletonWidget(
                      width: 90.w,
                      height: 15.h,
                      borderRadius: 8,
                    ),
                    vSpace(16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: [
                        for (var index = 0; index < 2; index++)
                          CustomSkeletonWidget(
                            width: 92.w,
                            height: 34.h,
                            borderRadius: 12,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        vSpace(20),
        Row(
          children: [
            CustomSkeletonWidget(
              width: 32.r,
              height: 32.r,
              borderRadius: 10,
              color: AppColors.lightSurfaceDeep,
            ),
            hSpace(10),
            CustomSkeletonWidget(width: 150.w, height: 20.h),
          ],
        ),
        vSpace(10),
        Row(
          children: [
            const Expanded(child: PublicPlayerProfileStatSkeletonWidget()),
            hSpace(12),
            const Expanded(child: PublicPlayerProfileStatSkeletonWidget()),
          ],
        ),
      ],
    );
  }
}

class PublicPlayerProfileStatSkeletonWidget extends StatelessWidget {
  const PublicPlayerProfileStatSkeletonWidget({super.key});

  @override
  Widget build(BuildContext context) => CustomCardWidget(
    padding: EdgeInsets.all(14.w),
    child: Row(
      children: [
        CustomSkeletonWidget(
          width: 36.r,
          height: 36.r,
          borderRadius: 12,
          color: AppColors.goldLight,
        ),
        hSpace(10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomSkeletonWidget(width: 42.w, height: 20.h),
              vSpace(6),
              CustomSkeletonWidget(width: 70.w, height: 12.h),
            ],
          ),
        ),
      ],
    ),
  );
}

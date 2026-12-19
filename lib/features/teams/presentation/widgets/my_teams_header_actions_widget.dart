import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter/services.dart';

import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/press_scale_widget.dart';

/// Compact team actions aligned beside the page title.
class MyTeamsHeaderActionsWidget extends StatelessWidget {
  const MyTeamsHeaderActionsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PressScaleWidget(
          child: Material(
            color: AppColors.goldLight,
            borderRadius: BorderRadius.circular(20.r),
            child: InkWell(
              borderRadius: BorderRadius.circular(20.r),
              onTap: () {
                HapticFeedback.selectionClick();
                Navigator.of(context).pushNamed(AppRoutes.rankings);
              },
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 8.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.emoji_events_outlined,
                      size: 14.r,
                      color: AppColors.goldDark,
                    ),
                    Padding(
                      padding: EdgeInsetsDirectional.only(start: 3.w),
                      child: Text(
                        'teams.list.rankings'.tr(context: context),
                        style: AppTextStyles.font12SemiBold.copyWith(
                          color: AppColors.goldDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 3.w),
          child: PressScaleWidget(
            child: Material(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(10.r),
              child: InkWell(
                borderRadius: BorderRadius.circular(10.r),
                onTap: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).pushNamed(AppRoutes.joinTeamByCode);
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    'teams.list.join_code'.tr(context: context),
                    maxLines: 1,
                    style: AppTextStyles.font12SemiBold.copyWith(
                      color: AppColors.brandNavy,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        PressScaleWidget(
          child: Material(
            color: AppColors.brandRed,
            borderRadius: BorderRadius.circular(10.r),
            child: InkWell(
              borderRadius: BorderRadius.circular(10.r),
              onTap: () {
                HapticFeedback.lightImpact();
                Navigator.of(context).pushNamed(AppRoutes.createTeam);
              },
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 7.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_rounded, size: 15.r, color: AppColors.white),
                    Padding(
                      padding: EdgeInsetsDirectional.only(start: 2.w),
                      child: Text(
                        'teams.list.new_team'.tr(context: context),
                        maxLines: 1,
                        style: AppTextStyles.font11Bold.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

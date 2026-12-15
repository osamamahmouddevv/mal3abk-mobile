import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';

class ChatScopeTabsWidget extends StatelessWidget {
  const ChatScopeTabsWidget({
    required this.isTeamSelected,
    required this.onTeamTap,
    required this.onGlobalTap,
    super.key,
  });

  final bool isTeamSelected;
  final VoidCallback onTeamTap;
  final VoidCallback onGlobalTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.lightSurface,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(11.r),
                onTap: isTeamSelected ? null : onTeamTap,
                child: Container(
                  margin: EdgeInsets.all(3.r),
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  decoration: BoxDecoration(
                    color: isTeamSelected
                        ? AppColors.white
                        : AppColors.transparent,
                    borderRadius: BorderRadius.circular(11.r),
                    boxShadow: isTeamSelected
                        ? const [
                            BoxShadow(
                              color: AppColors.navyShadow12,
                              blurRadius: 7,
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    'chat.team_tab'.tr(context: context),
                    textAlign: TextAlign.center,
                    style: isTeamSelected
                        ? AppTextStyles.font13SemiBold
                        : AppTextStyles.font13Regular,
                  ),
                ),
              ),
            ),
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(11.r),
                onTap: isTeamSelected ? onGlobalTap : null,
                child: Container(
                  margin: EdgeInsets.all(3.r),
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  decoration: BoxDecoration(
                    color: isTeamSelected
                        ? AppColors.transparent
                        : AppColors.white,
                    borderRadius: BorderRadius.circular(11.r),
                    boxShadow: isTeamSelected
                        ? null
                        : const [
                            BoxShadow(
                              color: AppColors.navyShadow12,
                              blurRadius: 7,
                            ),
                          ],
                  ),
                  child: Text(
                    'chat.global_tab'.tr(context: context),
                    textAlign: TextAlign.center,
                    style: isTeamSelected
                        ? AppTextStyles.font13Regular
                        : AppTextStyles.font13SemiBold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

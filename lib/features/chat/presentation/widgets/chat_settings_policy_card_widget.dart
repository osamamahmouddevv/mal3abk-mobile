import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';

class ChatSettingsPolicyCardWidget extends StatelessWidget {
  const ChatSettingsPolicyCardWidget({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsetsDirectional.only(
      start: 14.w,
      end: 14.w,
      top: 10.h,
      bottom: 10.h,
    ),
    decoration: BoxDecoration(
      color: AppColors.lightGrayBackground,
      borderRadius: BorderRadius.circular(14.r),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final policy in const [
          'chat.settings_policy_respect',
          'chat.settings_policy_abuse',
          'chat.settings_policy_spam',
          'chat.settings_policy_private_data',
          'chat.settings_policy_report',
        ])
          Padding(
            padding: EdgeInsets.symmetric(vertical: 3.h),
            child: Text(
              '• ${policy.tr(context: context)}',
              style: AppTextStyles.font12Regular,
              textAlign: TextAlign.start,
            ),
          ),
      ],
    ),
  );
}

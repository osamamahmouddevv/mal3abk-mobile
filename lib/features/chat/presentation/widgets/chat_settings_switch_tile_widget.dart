import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';

class ChatSettingsSwitchTileWidget extends StatelessWidget {
  const ChatSettingsSwitchTileWidget({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: EdgeInsets.only(bottom: 8.h),
    padding: EdgeInsetsDirectional.only(start: 8.w, end: 10.w),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(13.r),
      border: Border.all(color: AppColors.borderCard),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label.tr(context: context),
            style: AppTextStyles.font14SemiBold,
            textAlign: TextAlign.end,
          ),
        ),
        Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeTrackColor: AppColors.brandNavy,
          inactiveTrackColor: AppColors.lightSurfaceDeep,
          inactiveThumbColor: AppColors.white,
        ),
      ],
    ),
  );
}

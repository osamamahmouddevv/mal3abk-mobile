import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';

class ChatTypingIndicatorWidget extends StatelessWidget {
  const ChatTypingIndicatorWidget({required this.displayName, super.key});

  final String displayName;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Padding(
      padding: EdgeInsetsDirectional.only(start: 18.w, bottom: 4.h),
      child: Text(
        '$displayName يكتب...',
        style: AppTextStyles.font12Regular.copyWith(color: AppColors.brandNavy),
      ),
    ),
  );
}

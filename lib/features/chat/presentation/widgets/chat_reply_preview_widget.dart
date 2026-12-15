import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../data/models/chat_message_model.dart';

class ChatReplyPreviewWidget extends StatelessWidget {
  const ChatReplyPreviewWidget({
    required this.message,
    required this.isMine,
    required this.onTap,
    super.key,
  });

  final ChatMessageModel message;
  final bool isMine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: message.body,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: double.infinity,
          margin: EdgeInsets.only(bottom: 7.h),
          padding: EdgeInsetsDirectional.only(
            start: 9.w,
            end: 8.w,
            top: 5.h,
            bottom: 5.h,
          ),
          decoration: BoxDecoration(
            color: isMine ? AppColors.white10 : AppColors.lightSurface,
            borderRadius: BorderRadius.circular(9.r),
            border: BorderDirectional(
              start: BorderSide(
                color: isMine ? AppColors.accentGold : AppColors.brandRed,
                width: 3.w,
              ),
            ),
          ),
          child: Text(
            message.body,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.font11Regular.copyWith(
              color: isMine ? AppColors.onNavySoft : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

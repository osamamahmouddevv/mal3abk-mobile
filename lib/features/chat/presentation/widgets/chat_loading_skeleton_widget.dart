import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/widgets/custom_skeleton_widget.dart';

class ChatLoadingSkeletonWidget extends StatelessWidget {
  const ChatLoadingSkeletonWidget({super.key});

  @override
  Widget build(BuildContext context) => ListView.builder(
    padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 18.h),
    itemCount: 7,
    itemBuilder: (_, index) => Align(
      alignment: index.isEven
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: CustomSkeletonWidget(
        width: (150 + (index % 3) * 42).w,
        height: (46 + (index % 2) * 12).h,
        borderRadius: 18,
        color: AppColors.lightSurface,
      ),
    ),
  );
}

class ChatSettingsLoadingSkeletonWidget extends StatelessWidget {
  const ChatSettingsLoadingSkeletonWidget({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
    children: [
      CustomSkeletonWidget(width: 100.w, height: 20.h, borderRadius: 8),
      SizedBox(height: 10.h),
      CustomSkeletonWidget(
        width: double.infinity,
        height: 84.h,
        borderRadius: 20,
      ),
      SizedBox(height: 28.h),
      CustomSkeletonWidget(width: 130.w, height: 20.h, borderRadius: 8),
      SizedBox(height: 10.h),
      CustomSkeletonWidget(
        width: double.infinity,
        height: 280.h,
        borderRadius: 20,
      ),
    ],
  );
}

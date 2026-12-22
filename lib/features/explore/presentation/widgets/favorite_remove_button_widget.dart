import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_icons.dart';

class FavoriteRemoveButtonWidget extends StatelessWidget {
  const FavoriteRemoveButtonWidget({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.navyShadow15,
            offset: Offset(0, 1.h),
            blurRadius: 4.r,
          ),
        ],
      ),
      child: Material(
        color: AppColors.white,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Padding(
            padding: EdgeInsets.all(10.r),
            child: Icon(
              AppIcons.favorite,
              size: 20.r,
              color: AppColors.brandRed,
            ),
          ),
        ),
      ),
    );
  }
}

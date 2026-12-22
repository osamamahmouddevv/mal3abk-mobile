import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';

class VenueHeroButtonWidget extends StatelessWidget {
  const VenueHeroButtonWidget({
    required this.onTap,
    this.iconData,
    this.icon,
    super.key,
  });

  final IconData? iconData;

  /// Drawn instead of [iconData] when the icon animates by itself.
  final Widget? icon;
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
            padding: EdgeInsets.all(icon == null ? 12.r : 6.r),
            child: icon ??
                Icon(
                  iconData,
                  size: 20.r,
                  color: AppColors.brandNavy,
                ),
          ),
        ),
      ),
    );
  }
}

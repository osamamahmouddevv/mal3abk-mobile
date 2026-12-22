import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../styles/app_icons.dart';
import '../styles/app_colors.dart';

/// Bare white back arrow used on navy headers.
class AppOnDarkBackButtonWidget extends StatelessWidget {
  const AppOnDarkBackButtonWidget({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () => Navigator.of(context).maybePop(),
      borderRadius: BorderRadius.circular(12.r),
      child: Padding(
        padding: EdgeInsets.all(11.r),
        child: Icon(
          AppIcons.arrowBackRounded,
          size: 22.r,
          color: AppColors.white,
        ),
      ),
    );
  }
}

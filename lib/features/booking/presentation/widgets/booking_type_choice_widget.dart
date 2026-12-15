import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';

class BookingTypeChoiceWidget extends StatelessWidget {
  const BookingTypeChoiceWidget({
    required this.label,
    required this.selected,
    required this.icon,
    required this.onTap,
    this.enabled = true,
    super.key,
  });

  final String label;
  final bool selected;
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: enabled,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: enabled
                ? (selected ? AppColors.brandNavy : AppColors.white)
                : AppColors.lightSurface,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: enabled
                  ? (selected ? AppColors.brandNavy : AppColors.border)
                  : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18.r,
                color: enabled
                    ? (selected ? AppColors.white : AppColors.brandNavy)
                    : AppColors.mapLabel,
              ),
              vSpace(6),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.font13SemiBold.copyWith(
                    color: enabled
                        ? (selected ? AppColors.white : AppColors.brandNavy)
                        : AppColors.mapLabel,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

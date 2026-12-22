import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../animations/stretchy_pill_widget.dart';
import '../styles/app_colors.dart';
import '../styles/app_shadows.dart';
import 'custom_bottom_nav_bar_item_widget.dart';

class CustomBottomNavBarItem {
  const CustomBottomNavBarItem({
    required this.title,
    required this.icon,
    this.selectedIcon,
    this.badgeCount = 0,
    this.attention = false,
    this.isAction = false,
    this.action,
  });

  final String title;
  final IconData icon;
  final IconData? selectedIcon;
  final int badgeCount;
  final bool attention;
  final bool isAction;
  final VoidCallback? action;
}

class CustomBottomNavBarWidget extends StatelessWidget {
  const CustomBottomNavBarWidget({
    required this.currentIndex,
    required this.onTap,
    required this.items,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<CustomBottomNavBarItem> items;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: 12.h),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 12.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26.r),
          boxShadow: AppShadows.navBar,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26.r),
          child: BackdropFilter(
            // Frosted: content scrolling under the bar stays faintly visible.
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              padding: EdgeInsets.all(6.r),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(26.r),
                border: Border.all(color: AppColors.borderCard),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final itemWidth = constraints.maxWidth / items.length;
                  return Stack(
                    children: [
                      // One pill that glides to the selected tab instead of each tab
                      // fading its own background.
                      if (currentIndex >= 0 &&
                          currentIndex < items.length &&
                          !items[currentIndex].isAction)
                        StretchyPillWidget(
                          index: currentIndex,
                          itemWidth: itemWidth,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color.lerp(
                                    AppColors.brandNavy,
                                    AppColors.white,
                                    0.12,
                                  )!,
                                  AppColors.brandNavy,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(20.r),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.brandNavy.withValues(
                                    alpha: 0.35,
                                  ),
                                  blurRadius: 12.r,
                                  offset: Offset(0, 4.h),
                                ),
                              ],
                            ),
                          ),
                        ),
                      Row(
                        children: [
                          for (var index = 0; index < items.length; index++)
                            Expanded(
                              child: CustomBottomNavBarItemWidget(
                                item: items[index],
                                isSelected: currentIndex == index,
                                onTap:
                                    items[index].action ?? () => onTap(index),
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

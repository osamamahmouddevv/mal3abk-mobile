import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../animations/app_animations.dart';
import '../app/app_spaces.dart';
import '../styles/app_colors.dart';
import '../styles/app_text_styles.dart';
import 'custom_bottom_nav_bar_widget.dart';
import '../styles/app_icons.dart';

/// One nav bar tab. The selected pill behind it is drawn once by the bar and
/// glides between tabs; this widget animates its own icon and label.
class CustomBottomNavBarItemWidget extends HookWidget {
  const CustomBottomNavBarItemWidget({
    required this.item,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final CustomBottomNavBarItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20.r);
    if (item.isAction) {
      return Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: SizedBox(
            height: 52.h,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 32.r,
                  height: 28.h,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.brandRed,
                    borderRadius: BorderRadius.circular(11.r),
                  ),
                  child: Icon(
                    item.selectedIcon ?? item.icon,
                    size: 18.r,
                    color: AppColors.white,
                  ),
                ),
                hSpace(2),
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.font10Bold.copyWith(
                    color: AppColors.brandRed,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final color = isSelected ? AppColors.white : AppColors.textSecondary;
    final duration = AppAnimations.duration(context, AppAnimations.base);
    // A short hop of the icon each time this tab becomes the selected one.
    final hop = useAnimationController(
      duration: AppAnimations.duration(
        context,
        const Duration(milliseconds: 420),
      ),
      initialValue: 1,
    );
    final wasSelected = usePrevious(isSelected);
    final attention = useAnimationController(
      duration: const Duration(milliseconds: 520),
      initialValue: 0,
    );
    useEffect(() {
      if (isSelected && wasSelected == false) hop.forward(from: 0);
      return null;
    }, [isSelected]);
    useEffect(() {
      if (item.attention) {
        attention.repeat(reverse: true);
      } else {
        attention.stop();
        attention.value = 0;
      }
      return null;
    }, [item.attention]);

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () {
          if (!isSelected) HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: radius,
        child: Container(
          height: 52.h,
          padding: EdgeInsets.only(top: 5.h),
          child: Column(
            children: [
              AnimatedBuilder(
                animation: hop,
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, -5.h * (1 - (2 * hop.value - 1).abs())),
                  child: child,
                ),
                child: AnimatedScale(
                  scale: isSelected ? 1.12 : 1,
                  duration: duration,
                  curve: AppAnimations.spring,
                  child: AnimatedBuilder(
                    animation: attention,
                    builder: (context, child) {
                      final angle = item.attention
                          ? 0.12 * (attention.value * 2 - 1)
                          : 0.0;
                      return Transform.rotate(angle: angle, child: child);
                    },
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        TweenAnimationBuilder<Color?>(
                          tween: ColorTween(end: color),
                          duration: duration,
                          builder: (_, value, _) => Icon(
                            isSelected
                                ? item.selectedIcon ?? item.icon
                                : item.icon,
                            size: 22.r,
                            color: value ?? color,
                          ),
                        ),
                        if (item.attention)
                          PositionedDirectional(
                            top: -13.r,
                            end: -14.r,
                            child: Container(
                              width: 17.r,
                              height: 17.r,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.accentGold,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.white,
                                  width: 1.5,
                                ),
                              ),
                              child: Icon(
                                AppIcons.notificationsActiveRounded,
                                color: AppColors.goldDark,
                                size: 10.r,
                              ),
                            ),
                          ),
                        if (item.badgeCount > 0)
                          PositionedDirectional(
                            top: -9.r,
                            end: -11.r,
                            child: Container(
                              constraints: BoxConstraints(minWidth: 16.r),
                              height: 16.r,
                              padding: EdgeInsets.symmetric(horizontal: 4.w),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.brandRed,
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: AppColors.white,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                item.badgeCount > 99
                                    ? '99+'
                                    : '${item.badgeCount}',
                                style: AppTextStyles.font11Bold.copyWith(
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              hSpace(1),
              AnimatedDefaultTextStyle(
                duration: duration,
                style:
                    (isSelected
                            ? AppTextStyles.font11Bold
                            : AppTextStyles.font11Regular)
                        .copyWith(color: color),
                child: Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

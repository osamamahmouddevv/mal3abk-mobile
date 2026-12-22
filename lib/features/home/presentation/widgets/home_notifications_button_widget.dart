import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_icons.dart';

class HomeNotificationsButtonWidget extends StatefulWidget {
  const HomeNotificationsButtonWidget({
    required this.onTap,
    required this.unreadCount,
    super.key,
  });

  final VoidCallback onTap;
  final int unreadCount;

  @override
  State<HomeNotificationsButtonWidget> createState() =>
      _HomeNotificationsButtonWidgetState();
}

class _HomeNotificationsButtonWidgetState
    extends State<HomeNotificationsButtonWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  bool get _hasUnread => widget.unreadCount > 0;

  @override
  void initState() {
    super.initState();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant HomeNotificationsButtonWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.unreadCount != widget.unreadCount) _syncAnimation();
  }

  void _syncAnimation() {
    final reduceMotion = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    if (_hasUnread && !reduceMotion) {
      _controller.repeat();
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12.r);

    return Material(
      color: AppColors.lightGrayBackground,
      borderRadius: radius,
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: radius,
        child: Container(
          width: 44.r,
          height: 44.r,
          alignment: Alignment.center,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) => Transform.rotate(
              angle: _hasUnread
                  ? math.sin(_controller.value * math.pi * 2) * 0.12
                  : 0,
              alignment: Alignment.topCenter,
              child: child,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  AppIcons.notificationsRounded,
                  size: 22.r,
                  color: AppColors.brandNavy,
                ),
                if (_hasUnread)
                  PositionedDirectional(
                    end: -4.r,
                    top: -5.r,
                    child: Container(
                      constraints: BoxConstraints(
                        minWidth: 17.r,
                        minHeight: 17.r,
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 3.w),
                      decoration: BoxDecoration(
                        color: AppColors.brandRed,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.lightGrayBackground,
                          width: 2,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        widget.unreadCount > 99
                            ? '99+'
                            : '${widget.unreadCount}',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 8.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

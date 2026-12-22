import 'dart:ui' show ImageFilter;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/app_animations.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_shadows.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../main_shell/presentation/widgets/main_shell_scope_widget.dart';
import '../../../../core/styles/app_icons.dart';

enum HomeBookingSheetAction { explore, bookings }

class HomeBookingBottomSheetWidget extends StatefulWidget {
  const HomeBookingBottomSheetWidget({this.backgroundProgress, super.key});

  final ValueNotifier<double>? backgroundProgress;

  static Future<void> show(BuildContext context) async {
    final progress = MainShellScopeWidget.bookingSheetProgressOf(context);
    progress?.value = 1;
    late final HomeBookingSheetAction? action;
    try {
      action = await showGeneralDialog<HomeBookingSheetAction>(
        context: context,
        useRootNavigator: true,
        barrierDismissible: true,
        barrierLabel: 'home.quick_booking.dismiss'.tr(context: context),
        barrierColor: Colors.transparent,
        transitionDuration: AppAnimations.duration(context, AppAnimations.base),
        pageBuilder: (_, _, _) =>
            HomeBookingBottomSheetWidget(backgroundProgress: progress),
        transitionBuilder: (context, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: AppAnimations.emphasizedDecelerate,
          );
          if (AppAnimations.isReduced(context)) {
            return FadeTransition(opacity: curved, child: child);
          }
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.12),
                end: Offset.zero,
              ).animate(curved),
              child: ScaleTransition(
                alignment: Alignment.bottomCenter,
                scale: Tween<double>(begin: 0.9, end: 1).animate(curved),
                child: child,
              ),
            ),
          );
        },
      );
    } finally {
      progress?.value = 0;
    }
    if (!context.mounted) return;
    switch (action) {
      case HomeBookingSheetAction.explore:
        MainShellScopeWidget.switchTab(
          context,
          MainShellScopeWidget.exploreTab,
        );
      case HomeBookingSheetAction.bookings:
        MainShellScopeWidget.switchTab(
          context,
          MainShellScopeWidget.bookingsTab,
        );
      case null:
        return;
    }
  }

  @override
  State<HomeBookingBottomSheetWidget> createState() =>
      _HomeBookingBottomSheetWidgetState();
}

class _HomeBookingBottomSheetWidgetState
    extends State<HomeBookingBottomSheetWidget> {
  double dragDistance = 0;
  double backgroundProgress = 1;

  @override
  void initState() {
    super.initState();
    widget.backgroundProgress?.value = backgroundProgress;
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppAnimations.isReduced(context);
    final dragLimit = 180.h;
    final sheetOffset = dragDistance * 0.62;

    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () =>
                  Navigator.of(context, rootNavigator: true).maybePop(),
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: reduced ? 0 : 10 * backgroundProgress,
                  sigmaY: reduced ? 0 : 10 * backgroundProgress,
                ),
                child: ColoredBox(
                  color: AppColors.brandNavy.withValues(
                    alpha: 0.24 * backgroundProgress,
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Transform.translate(
              offset: Offset(0, sheetOffset),
              child: GestureDetector(
                onVerticalDragUpdate: (details) {
                  final nextDistance = (dragDistance + details.delta.dy * 0.68)
                      .clamp(0.0, dragLimit)
                      .toDouble();
                  setState(() {
                    dragDistance = nextDistance;
                    backgroundProgress = 1 - (nextDistance / dragLimit);
                  });
                  widget.backgroundProgress?.value = backgroundProgress;
                },
                onVerticalDragEnd: (details) {
                  if ((details.primaryVelocity ?? 0) > 720 ||
                      dragDistance > 112.h) {
                    widget.backgroundProgress?.value = 0;
                    Navigator.of(context, rootNavigator: true).maybePop();
                    return;
                  }
                  setState(() {
                    dragDistance = 0;
                    backgroundProgress = 1;
                  });
                  widget.backgroundProgress?.value = 1;
                },
                child: Container(
                  width: double.infinity,
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.7,
                  ),
                  padding: EdgeInsets.fromLTRB(
                    20.w,
                    14.h,
                    20.w,
                    MediaQuery.paddingOf(context).bottom + 16.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28.r),
                    ),
                    boxShadow: AppShadows.card,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 40.w,
                            height: 4.h,
                            decoration: BoxDecoration(
                              color: AppColors.borderInput,
                              borderRadius: BorderRadius.circular(2.r),
                            ),
                          ),
                        ),
                        hSpace(20),
                        Text(
                          'home.quick_booking.title'.tr(context: context),
                          textAlign: TextAlign.center,
                          style: AppTextStyles.font20Bold,
                        ),
                        hSpace(8),
                        Text(
                          'home.quick_booking.subtitle'.tr(context: context),
                          textAlign: TextAlign.center,
                          style: AppTextStyles.font13Regular.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        hSpace(22),
                        CustomButton(
                          text: 'home.quick_booking.find_pitch'.tr(
                            context: context,
                          ),
                          icon: Icon(
                            AppIcons.searchRounded,
                            color: AppColors.white,
                            size: 20.r,
                          ),
                          height: 54.h,
                          borderRadius: 14,
                          onTap: () => Navigator.of(
                            context,
                            rootNavigator: true,
                          ).pop(HomeBookingSheetAction.explore),
                        ),
                        hSpace(10),
                        CustomButton(
                          text: 'home.quick_booking.my_bookings'.tr(
                            context: context,
                          ),
                          type: CustomButtonType.outline,
                          height: 52.h,
                          borderRadius: 14,
                          borderColor: AppColors.borderInput,
                          textStyle: AppTextStyles.font15Bold.copyWith(
                            color: AppColors.brandNavy,
                          ),
                          onTap: () => Navigator.of(
                            context,
                            rootNavigator: true,
                          ).pop(HomeBookingSheetAction.bookings),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

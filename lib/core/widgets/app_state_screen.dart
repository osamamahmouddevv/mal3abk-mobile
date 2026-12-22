import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../app/app_spaces.dart';
import '../styles/app_assets.dart';
import '../styles/app_colors.dart';
import '../styles/app_shadows.dart';
import '../styles/app_text_styles.dart';
import 'custom_button.dart';
import 'mal3abak_loading_widget.dart';
import '../styles/app_icons.dart';

enum AppStateScreenMode { splash, forceUpdate, maintenance }

/// The shared visual language for app-level states that block the main shell.
/// The mode is intentionally kept in presentation; routing and API decisions
/// remain in the existing splash and maintenance layers.
class AppStateScreen extends StatelessWidget {
  const AppStateScreen({
    required this.mode,
    super.key,
    this.message,
    this.onAction,
  });

  final AppStateScreenMode mode;
  final String? message;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: Scaffold(
      backgroundColor: mode == AppStateScreenMode.splash
          ? AppColors.brandPrimaryDark
          : AppColors.pageBackground,
      body: SafeArea(
        child: AppStateContent(
          mode: mode,
          message: message,
          onAction: onAction,
        ),
      ),
    ),
  );
}

class AppStateContent extends StatelessWidget {
  const AppStateContent({
    required this.mode,
    super.key,
    this.message,
    this.onAction,
  });

  final AppStateScreenMode mode;
  final String? message;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    if (mode == AppStateScreenMode.splash) {
      return const _SplashContent();
    }

    final isMaintenance = mode == AppStateScreenMode.maintenance;
    final title = isMaintenance
        ? 'app_state.maintenance_title'.tr()
        : 'app_state.update_title'.tr();
    final description = isMaintenance
        ? (message?.trim().isNotEmpty == true
              ? message!.trim()
              : 'app_state.maintenance_description'.tr())
        : 'app_state.update_description'.tr();

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 320.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StateIcon(
                icon: isMaintenance
                    ? AppIcons.buildRounded
                    : AppIcons.downloadRounded,
                backgroundColor: isMaintenance
                    ? AppColors.goldLight
                    : AppColors.lightSurface,
                iconColor: isMaintenance
                    ? AppColors.goldDark
                    : AppColors.brandNavy,
              ),
              hSpace(22),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.font20Bold.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              hSpace(10),
              Text(
                description,
                textAlign: TextAlign.center,
                style: AppTextStyles.font13Regular.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.55,
                ),
              ),
              hSpace(24),
              CustomButton(
                text: isMaintenance
                    ? 'common.retry'.tr()
                    : 'app_state.update_action'.tr(),
                onTap: onAction ?? () {},
                width: 240.w,
                height: 50.h,
                borderRadius: 15,
                type: isMaintenance
                    ? CustomButtonType.outline
                    : CustomButtonType.primary,
                boxShadow: isMaintenance ? null : AppShadows.redGlow,
                textStyle: AppTextStyles.font15SemiBold.copyWith(
                  color: isMaintenance ? AppColors.brandNavy : AppColors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SplashContent extends StatelessWidget {
  const _SplashContent();

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(AppAssets.wordmarkWhite, width: 190.w),
        hSpace(9),
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'MAL'),
              TextSpan(
                text: '3',
                style: TextStyle(
                  color: AppColors.brandRed,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const TextSpan(text: 'ABK'),
            ],
          ),
          textDirection: TextDirection.ltr,
          style: AppTextStyles.font12Regular.copyWith(
            color: AppColors.onNavyMuted,
            letterSpacing: 0.3,
          ),
        ),
        hSpace(28),
        SizedBox(
          width: 20.r,
          height: 20.r,
          child: const Mal3abakLoadingWidget(),
        ),
      ],
    ),
  );
}

class _StateIcon extends StatelessWidget {
  const _StateIcon({
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) => Container(
    width: 64.r,
    height: 64.r,
    decoration: BoxDecoration(
      color: backgroundColor,
      shape: BoxShape.circle,
      border: Border.all(color: AppColors.white, width: 2),
      boxShadow: AppShadows.card,
    ),
    child: Icon(icon, color: iconColor, size: 30.r),
  );
}

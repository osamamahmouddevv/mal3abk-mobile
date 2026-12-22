import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../app/app_spaces.dart';
import '../styles/app_colors.dart';
import '../styles/app_text_styles.dart';
import 'custom_button.dart';
import 'fade_slide_in_widget.dart';
import 'state_illustration_widget.dart';
import 'mal3abak_loading_widget.dart';
import '../styles/app_icons.dart';

/// Full-area empty, error or loading state: an illustrated icon, a short
/// title, one line of guidance and an optional next step.
class CustomStateWidget extends StatelessWidget {
  const CustomStateWidget({
    required this.title,
    required this.description,
    super.key,
    this.icon,
    this.actionText,
    this.onActionTap,
    this.isLoading = false,
    this.footer,
  });

  /// Extra next steps under the action, e.g. ways out of an empty search.
  final Widget? footer;

  final String title;
  final String description;
  final Widget? icon;
  final String? actionText;
  final VoidCallback? onActionTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isMaintenance = title == 'maintenance.title'.tr(context: context);
    final stateIcon =
        icon ??
        (isMaintenance
            ? const Icon(AppIcons.constructionRounded, size: 48)
            : null);
    final stateDescription = isMaintenance && description.isEmpty
        ? 'maintenance.description'.tr(context: context)
        : description;

    return LayoutBuilder(
      builder: (context, constraints) {
        final content = Padding(
          padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 40.h),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 300.w),
            child: FadeSlideInWidget(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isLoading) ...[
                    RSizedBox(
                      width: 48.w,
                      height: 48.h,
                      child: const Mal3abakLoadingWidget(),
                    ),
                    hSpace(24),
                  ] else if (stateIcon != null) ...[
                    StateIllustrationWidget(icon: stateIcon),
                    hSpace(24),
                  ],
                  Text(
                    title,
                    style: AppTextStyles.font18Bold.copyWith(
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  hSpace(8),
                  Text(
                    stateDescription,
                    style: AppTextStyles.font14Regular.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.6,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (actionText != null && onActionTap != null) ...[
                    hSpace(28),
                    CustomButton(
                      text: actionText!,
                      onTap: onActionTap!,
                      width: 200.w,
                      height: 48.h,
                    ),
                  ],
                  if (footer != null) ...[hSpace(20), footer!],
                ],
              ),
            ),
          ),
        );

        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.hasBoundedHeight
                  ? constraints.maxHeight
                  : 0,
            ),
            child: Center(child: content),
          ),
        );
      },
    );
  }
}

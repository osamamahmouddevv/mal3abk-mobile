import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/widgets/app_on_dark_back_button_widget.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/styles/app_assets.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/theme/app_system_ui.dart';
import '../../../../core/utils/media_url.dart';
import '../../../../core/styles/app_icons.dart';

class TeamProfileHeroWidget extends StatelessWidget {
  const TeamProfileHeroWidget({
    required this.initials,
    required this.avatarColor,
    required this.name,
    required this.meta,
    required this.badgeText,
    super.key,
    this.avatarTextColor = AppColors.white,
    this.rankedBadge = true,
    this.logoUrl,
    this.onEdit,
  });

  final String initials;
  final Color avatarColor;
  final Color avatarTextColor;
  final String name;
  final String meta;
  final String badgeText;
  final String? logoUrl;
  final VoidCallback? onEdit;

  /// Gold rank pill; otherwise a translucent "not ranked yet" pill.
  final bool rankedBadge;

  @override
  Widget build(BuildContext context) {
    final resolvedLogoUrl = MediaUrl.resolve(logoUrl);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppSystemUi.onDark,
      child: Container(
        color: AppColors.brandNavy,
        child: Stack(
          children: [
            Positioned.fill(
              child: SvgPicture.asset(
                AppAssets.teamHeroPattern,
                fit: BoxFit.fill,
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 18.h),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const AppOnDarkBackButtonWidget(),
                        if (onEdit != null)
                          CustomButton(
                            text: 'teams.edit_profile.edit_short'.tr(
                              context: context,
                            ),
                            type: CustomButtonType.outline,
                            height: 38.h,
                            borderRadius: 12,
                            borderColor: AppColors.white25,
                            foregroundColor: AppColors.white,
                            icon: Icon(
                              AppIcons.editOutlined,
                              size: 16.r,
                              color: AppColors.white,
                            ),
                            textStyle: AppTextStyles.font12SemiBold.copyWith(
                              color: AppColors.white,
                            ),
                            onTap: onEdit!,
                          )
                        else
                          Container(width: 44.r),
                      ],
                    ),
                    hSpace(12),
                    Container(
                      width: 86.r,
                      height: 86.r,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: avatarColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.white25, width: 3),
                      ),
                      child: resolvedLogoUrl != null
                          ? ClipOval(
                              child: CachedNetworkImage(
                                imageUrl: resolvedLogoUrl,
                                width: 86.r,
                                height: 86.r,
                                fit: BoxFit.cover,
                                errorWidget: (_, _, _) => _buildInitials(),
                                placeholder: (_, _) => _buildInitials(),
                              ),
                            )
                          : _buildInitials(),
                    ),
                    hSpace(4),
                    Text(
                      name,
                      style: AppTextStyles.font22Bold.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                    hSpace(10),
                    Text(
                      meta,
                      style: AppTextStyles.font13Regular.copyWith(
                        color: AppColors.onNavyMuted,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    hSpace(12),
                    Container(
                      height: 27.h,
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      decoration: BoxDecoration(
                        color: rankedBadge
                            ? AppColors.accentGold
                            : AppColors.white14,
                        borderRadius: BorderRadius.circular(13.5.r),
                      ),
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          badgeText,
                          style: AppTextStyles.font12Bold.copyWith(
                            color: rankedBadge
                                ? AppColors.brandNavy
                                : AppColors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitials() => Text(
    initials,
    style: AppTextStyles.font28Bold.copyWith(color: avatarTextColor),
  );
}

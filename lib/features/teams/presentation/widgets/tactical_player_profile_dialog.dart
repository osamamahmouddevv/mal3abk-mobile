import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/utils/media_url.dart';
import '../../data/models/team_member_model.dart';
import '../../../../core/styles/app_icons.dart';

class TacticalPlayerProfileDialog extends StatelessWidget {
  const TacticalPlayerProfileDialog({required this.member, super.key});

  final TeamMemberModel member;

  @override
  Widget build(BuildContext context) {
    final name = member.playerName ?? '—';
    final avatarUrl = MediaUrl.resolve(member.avatarUrl);
    final role = switch (member.role) {
      1 => 'teams.roles.captain'.tr(context: context),
      2 => 'teams.roles.vice_captain'.tr(context: context),
      _ => 'teams.roles.member'.tr(context: context),
    };

    return Dialog(
      backgroundColor: AppColors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(26.r),
          boxShadow: const [
            BoxShadow(
              color: AppColors.navyShadow30,
              blurRadius: 28,
              offset: Offset(0, 14),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: AlignmentDirectional.topEnd,
              child: IconButton(
                tooltip: 'teams.tactics.player_card_close'.tr(context: context),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(AppIcons.closeRounded),
              ),
            ),
            Container(
              width: 86.r,
              height: 86.r,
              decoration: const BoxDecoration(
                color: AppColors.brandNavy,
                shape: BoxShape.circle,
              ),
              clipBehavior: Clip.antiAlias,
              child: avatarUrl == null || avatarUrl.isEmpty
                  ? Center(
                      child: Text(
                        _initials(name),
                        style: AppTextStyles.font24Bold.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    )
                  : CachedNetworkImage(
                      imageUrl: avatarUrl,
                      fit: BoxFit.cover,
                      errorWidget: (_, _, _) => Center(
                        child: Text(
                          _initials(name),
                          style: AppTextStyles.font24Bold.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
            ),
            SizedBox(height: 14.h),
            Text(
              name,
              style: AppTextStyles.font20Bold,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 6.h),
            Text(role, style: AppTextStyles.font13Regular),
            if (member.position?.trim().isNotEmpty == true) ...[
              SizedBox(height: 8.h),
              _InfoPill(
                icon: AppIcons.sportsSoccerRounded,
                text: member.position!,
              ),
            ],
            SizedBox(height: 18.h),
            CustomButton(
              text: 'teams.tactics.player_card_profile'.tr(context: context),
              height: 48.h,
              borderRadius: 14,
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(
                  AppRoutes.playerProfile,
                  arguments: member.playerId,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    final values = parts.take(2).map((part) => part.substring(0, 1));
    return values.join().toUpperCase();
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.lightSurface,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16.r, color: AppColors.brandNavy),
            SizedBox(width: 6.w),
            Text(text, style: AppTextStyles.font13SemiBold),
          ],
        ),
      ),
    );
  }
}

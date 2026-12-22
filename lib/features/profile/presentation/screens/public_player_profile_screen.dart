import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/styles/app_assets.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_shadows.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/media_url.dart';
import '../../../../core/widgets/custom_app_bar_widget.dart';
import '../../../../core/widgets/custom_card_widget.dart';
import '../../../../core/widgets/custom_state_widget.dart';
import '../../../../core/widgets/fade_slide_in_widget.dart';
import '../../data/models/public_player_profile_model.dart';
import '../cubit/public_player_profile_cubit.dart';
import '../cubit/public_player_profile_state.dart';
import '../widgets/public_player_profile_skeleton_widget.dart';
import '../../../../core/styles/app_icons.dart';

class PublicPlayerProfileScreen extends StatelessWidget {
  const PublicPlayerProfileScreen({required this.playerId, super.key});

  final String playerId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: CustomAppBarWidget(
        title: 'profile.player_profile'.tr(context: context),
      ),
      body: SafeArea(
        child: BlocBuilder<PublicPlayerProfileCubit, PublicPlayerProfileState>(
          builder: (context, state) {
            if (state is PublicPlayerProfileError) {
              return CustomStateWidget(
                title: state.message.tr(context: context),
                description: '',
                actionText: 'common.retry'.tr(context: context),
                onActionTap: () =>
                    context.read<PublicPlayerProfileCubit>().load(playerId),
              );
            }
            if (state is! PublicPlayerProfileSuccess) {
              return const PublicPlayerProfileSkeletonWidget();
            }
            final profile = state.profile;
            final avatar = MediaUrl.resolve(profile.avatarUrl);
            return ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                FadeSlideInWidget(
                  child: _PlayerIdentityCard(
                    profile: profile,
                    avatarUrl: avatar,
                  ),
                ),
                SizedBox(height: 20.h),
                FadeSlideInWidget(
                  index: 1,
                  child: _SectionHeader(
                    icon: AppIcons.sportsSoccerRounded,
                    title: 'profile.matches_section_title'.tr(context: context),
                  ),
                ),
                SizedBox(height: 10.h),
                if (profile.stats != null)
                  FadeSlideInWidget(
                    index: 2,
                    child: Row(
                      children: [
                        Expanded(
                          child: _Stat(
                            icon: AppIcons.sportsSoccerRounded,
                            label: 'profile.matches_played'.tr(
                              context: context,
                            ),
                            value: '${profile.stats!.matchesPlayed}',
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _Stat(
                            icon: AppIcons.groupsRounded,
                            label: 'profile.teams_count'.tr(context: context),
                            value: '${profile.stats!.teamsCount}',
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  FadeSlideInWidget(
                    index: 2,
                    child: CustomCardWidget(
                      child: Row(
                        children: [
                          Container(
                            width: 40.r,
                            height: 40.r,
                            decoration: BoxDecoration(
                              color: AppColors.lightSurface,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Icon(
                              AppIcons.eventBusyRounded,
                              color: AppColors.textMuted,
                              size: 20.r,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              'profile.matches_section_empty'.tr(
                                context: context,
                              ),
                              style: AppTextStyles.font13Regular,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PlayerIdentityCard extends StatelessWidget {
  const _PlayerIdentityCard({required this.profile, required this.avatarUrl});

  final PublicPlayerProfileModel profile;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final attributes = [
      ...profile.positions.map(
        (position) => _ProfileAttribute(
          icon: AppIcons.sportsSoccerRounded,
          label: _localizedPosition(context, position),
        ),
      ),
      if (profile.skillLevel case final skillLevel?)
        _ProfileAttribute(
          icon: AppIcons.autoAwesomeRounded,
          label: _localizedSkillLevel(context, skillLevel),
        ),
    ];

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColors.borderCard),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          SizedBox(
            height: 112.h,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.brandNavy,
                          AppColors.brandPrimaryLight,
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: SvgPicture.asset(
                    AppAssets.teamHeroPattern,
                    fit: BoxFit.cover,
                  ),
                ),
                PositionedDirectional(
                  top: 16.h,
                  start: 16.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white10,
                      borderRadius: BorderRadius.circular(999.r),
                      border: Border.all(color: AppColors.white25),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          AppIcons.verifiedRounded,
                          size: 14.r,
                          color: AppColors.accentGold,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          'profile.player_badge'.tr(context: context),
                          style: AppTextStyles.font11Bold.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: -44.r,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: EdgeInsets.all(4.r),
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                      ),
                      child: CircleAvatar(
                        radius: 42.r,
                        backgroundColor: AppColors.brandNavy,
                        foregroundImage: avatarUrl == null
                            ? null
                            : CachedNetworkImageProvider(avatarUrl!),
                        child: Text(
                          profile.fullName.initials,
                          style: AppTextStyles.font24Bold.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(18.w, 52.h, 18.w, 20.h),
            child: Column(
              children: [
                Text(
                  profile.fullName,
                  style: AppTextStyles.font20Bold,
                  textAlign: TextAlign.center,
                ),
                if (profile.city?.trim().isNotEmpty ?? false) ...[
                  SizedBox(height: 8.h),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        AppIcons.locationOnRounded,
                        size: 16.r,
                        color: AppColors.brandRed,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        profile.city!,
                        style: AppTextStyles.font13SemiBold.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
                if (attributes.isNotEmpty) ...[
                  SizedBox(height: 16.h),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: [
                      for (final attribute in attributes)
                        _AttributeChip(attribute: attribute),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileAttribute {
  const _ProfileAttribute({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

class _AttributeChip extends StatelessWidget {
  const _AttributeChip({required this.attribute});

  final _ProfileAttribute attribute;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.lightSurface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.borderCard),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(attribute.icon, size: 15.r, color: AppColors.brandNavy),
          SizedBox(width: 6.w),
          Text(attribute.label, style: AppTextStyles.font12SemiBold),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => CustomCardWidget(
    padding: EdgeInsets.all(14.w),
    child: Row(
      children: [
        Container(
          width: 36.r,
          height: 36.r,
          decoration: BoxDecoration(
            color: AppColors.goldLight,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Icon(icon, color: AppColors.goldDark, size: 19.r),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: AppTextStyles.font20Bold),
              SizedBox(height: 2.h),
              Text(label, style: AppTextStyles.font12Regular),
            ],
          ),
        ),
      ],
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32.r,
          height: 32.r,
          decoration: BoxDecoration(
            color: AppColors.brandNavy,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(icon, color: AppColors.white, size: 17.r),
        ),
        SizedBox(width: 10.w),
        Text(title, style: AppTextStyles.font17Bold),
      ],
    );
  }
}

String _localizedPosition(BuildContext context, String value) {
  final key = switch (value.trim()) {
    'Goalkeeper' => 'onboarding.profile_setup.pos_gk',
    'Defender' => 'onboarding.profile_setup.pos_def',
    'Midfielder' => 'onboarding.profile_setup.pos_mid',
    'Forward' => 'onboarding.profile_setup.pos_fwd',
    _ => null,
  };
  return key == null ? value : key.tr(context: context);
}

String _localizedSkillLevel(BuildContext context, String value) {
  final key = switch (value.trim()) {
    'Beginner' => 'onboarding.profile_setup.level_beg_title',
    'Intermediate' => 'onboarding.profile_setup.level_mid_title',
    'Advanced' => 'onboarding.profile_setup.level_adv_title',
    _ => null,
  };
  return key == null ? value : key.tr(context: context);
}

import 'dart:ui' show ImageFilter;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../reference/presentation/cubit/governorates_cubit.dart';
import '../cubit/home_feed_cubit.dart';
import '../cubit/home_feed_state.dart';
import 'home_area_sheet_widget.dart';
import 'home_location_label_bloc_builder.dart';
import 'home_notifications_button_bloc_builder.dart';
import 'home_chat_unread_button_widget.dart';
import '../../../../core/styles/app_icons.dart';

/// The area the feed is for (tap to change it) and the notifications bell.
class HomeLocationHeaderWidget extends StatelessWidget {
  const HomeLocationHeaderWidget({this.overlapsContent = false, super.key});

  final bool overlapsContent;

  @override
  Widget build(BuildContext context) {
    Future<void> changeArea() async {
      HapticFeedback.selectionClick();
      final feed = context.read<HomeFeedCubit>();
      final current = feed.state is HomeFeedSuccess
          ? (feed.state as HomeFeedSuccess).located
          : null;
      final picked = await HomeAreaSheetWidget.show(
        context,
        governorates: context.read<GovernoratesCubit>(),
        initialCity: current?.city,
        initialArea: current?.area,
      );
      if (picked == null) return;
      if (picked.nearMe) {
        final found = await feed.showNearMe();
        if (!found && context.mounted) {
          AppTopSnackBar.showInfo(
            context,
            'home.location_unavailable'.tr(context: context),
            actionLabel: 'common.settings'.tr(context: context),
            onAction: () => const LocationService().openAppSettings(),
          );
        }
      } else if (picked.city == null) {
        await feed.showAllEgypt();
      } else {
        await feed.fetchFeed(city: picked.city, area: picked.area);
      }
    }

    final content = Container(
      decoration: BoxDecoration(
        color: overlapsContent
            ? AppColors.brandNavy.withValues(alpha: 0.9)
            : AppColors.brandNavy,
        border: overlapsContent
            ? Border(
                bottom: BorderSide(
                  color: AppColors.white.withValues(alpha: 0.12),
                  width: 0.5,
                ),
              )
            : null,
      ),
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: InkWell(
                onTap: changeArea,
                borderRadius: BorderRadius.circular(14.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 4.h),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40.r,
                        height: 40.r,
                        decoration: const BoxDecoration(
                          color: AppColors.white10,
                          shape: BoxShape.circle,
                        ),
                        padding: EdgeInsets.all(10.r),
                        child: Icon(
                          AppIcons.mapPinSmall,
                          size: 20.r,
                          color: AppColors.brandRed,
                        ),
                      ),
                      vSpace(10),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'home.current_location'.tr(context: context),
                              style: AppTextStyles.font12Regular.copyWith(
                                color: AppColors.onNavyMuted,
                              ),
                            ),
                            hSpace(1),
                            Row(
                              children: [
                                const Flexible(
                                  child: HomeLocationLabelBlocBuilder(),
                                ),
                                vSpace(2),
                                Icon(
                                  AppIcons.keyboardArrowDownRounded,
                                  size: 20.r,
                                  color: AppColors.white,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          vSpace(12),
          const HomeChatUnreadButtonWidget(),
          const HomeNotificationsButtonBlocBuilder(),
        ],
      ),
    );
    if (!overlapsContent) return content;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: content,
      ),
    );
  }
}

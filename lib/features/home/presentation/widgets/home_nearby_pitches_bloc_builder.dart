import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/state_switcher_widget.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/empty_note_box_widget.dart';
import '../../../main_shell/presentation/widgets/main_shell_scope_widget.dart';
import '../../data/models/located_home_feed_model.dart';
import '../cubit/home_feed_cubit.dart';
import '../cubit/home_feed_state.dart';
import 'home_nearby_pitch_card_widget.dart';
import 'home_nearby_pitches_skeleton_widget.dart';

class HomeNearbyPitchesBlocBuilder extends StatelessWidget {
  const HomeNearbyPitchesBlocBuilder({
    required this.scrollController,
    required this.reduceMotion,
    super.key,
  });

  final ScrollController scrollController;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode;
    final padding = EdgeInsets.symmetric(horizontal: 16.w);

    return BlocBuilder<HomeFeedCubit, HomeFeedState>(
      builder: (context, state) {
        return Column(
          children: [
            Padding(
              padding: padding,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'home.nearby_pitches'.tr(context: context),
                      style: AppTextStyles.font16Bold,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  vSpace(10),
                  GestureDetector(
                    onTap: () => MainShellScopeWidget.switchTab(
                      context,
                      MainShellScopeWidget.exploreTab,
                    ),
                    child: Text(
                      'home.see_all'.tr(context: context),
                      style: AppTextStyles.font13SemiBold.copyWith(
                        color: AppColors.brandRed,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.brandRed,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            hSpace(12),
            StateSwitcherWidget(
              stateKey: state.runtimeType,
              child: switch (state) {
                HomeFeedSuccess(located: LocatedHomeFeedModel(:final feed))
                    when feed.nearby.items.isNotEmpty =>
                  SizedBox(
                    height: 187.h,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: padding,
                      clipBehavior: Clip.none,
                      itemCount: feed.nearby.items.length,
                      separatorBuilder: (_, _) => vSpace(12),
                      itemBuilder: (context, index) {
                        final venue = feed.nearby.items[index];
                        final next = venue.nextAvailableStartUtc;
                        final isAvailableNow =
                            next != null &&
                            CairoTime.parseUtc(next).isBefore(
                              DateTime.now().toUtc().add(
                                const Duration(hours: 1),
                              ),
                            );
                        return HomeNearbyPitchCardWidget(
                          venueId: venue.venueId,
                          scrollController: scrollController,
                          reduceMotion: reduceMotion,
                          imageUrl: venue.coverPhotoUrl,
                          name: venue.name,
                          isAvailableNow: isAvailableNow,
                          price: venue.fromHourlyPrice == null
                              ? ''
                              : 'common.price_egp'.tr(
                                  context: context,
                                  args: [
                                    venue.fromHourlyPrice!
                                        .round()
                                        .toLocalizedDigits(lang),
                                  ],
                                ),
                          dist: [
                            venue.area,
                            if (venue.pitchTypes.isNotEmpty)
                              venue.pitchTypes.join(' · '),
                          ].join(' · '),
                          slot: next == null
                              ? 'home.no_slots_soon'.tr(context: context)
                              : 'explore.next_available'.tr(
                                  context: context,
                                  args: [
                                    CairoTime.dayAndTime(
                                      CairoTime.parseUtc(next),
                                      lang,
                                    ),
                                  ],
                                ),
                          onTap: () => Navigator.of(context).pushNamed(
                            AppRoutes.venueProfile,
                            arguments: (
                              venueId: venue.venueId,
                              heroPhotoUrl: venue.coverPhotoUrl,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                HomeFeedSuccess() => Padding(
                  padding: padding,
                  child: EmptyNoteBoxWidget(
                    text: 'home.no_nearby'.tr(context: context),
                  ),
                ),
                HomeFeedError(:final message) => Padding(
                  padding: padding,
                  child: EmptyNoteBoxWidget(text: message.tr(context: context)),
                ),
                _ => HomeNearbyPitchesSkeletonWidget(padding: padding),
              },
            ),
          ],
        );
      },
    );
  }
}

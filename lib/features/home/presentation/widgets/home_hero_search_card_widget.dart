import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/local_storage/secure_storage.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_assets.dart';
import '../../../../core/styles/app_shadows.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../explore/data/models/explore_filter_model.dart';
import '../../../main_shell/presentation/widgets/main_shell_scope_widget.dart';
import '../../data/models/play_time_model.dart';
import '../cubit/home_feed_cubit.dart';
import '../cubit/home_feed_state.dart';
import 'home_hero_pill_widget.dart';
import 'home_play_time_sheet_widget.dart';
import '../../../../core/styles/app_icons.dart';

/// "When do you want to play?": the player picks a day this week and a
/// kick-off hour, and the search opens Explore with venues free then.
///
/// Until the player picks, the card offers the hour they usually search for,
/// else the earliest free slot near them, else the next hour ahead.
class HomeHeroSearchCardWidget extends HookWidget {
  const HomeHeroSearchCardWidget({
    this.collapseProgress = 0,
    this.reduceMotion = false,
    super.key,
  });

  final double collapseProgress;
  final bool reduceMotion;

  /// The kick-off hour of the player's last search.
  static const String usualHourKey = 'home_usual_play_hour';

  @override
  Widget build(BuildContext context) {
    final collapse = collapseProgress.clamp(0.0, 1.0);
    final lang = context.locale.languageCode;
    final usualHour = useState<int?>(null);
    final picked = useState<PlayTimeModel?>(null);

    useEffect(() {
      SharedPrefHelper.getString(usualHourKey).then((value) {
        if (context.mounted) usualHour.value = int.tryParse(value);
      }, onError: (_) {});
      return null;
    }, const []);

    final freeSlotUtc = context.select<HomeFeedCubit, String?>(
      (cubit) => switch (cubit.state) {
        HomeFeedSuccess(:final located) => _earliest([
          for (final venue in located.feed.nearby.items)
            venue.nextAvailableStartUtc,
        ]),
        _ => null,
      },
    );

    final choice =
        picked.value ??
        PlayTimeModel.suggest(
          CairoTime.now(),
          usualHour: usualHour.value,
          freeSlotCairo: freeSlotUtc == null
              ? null
              : CairoTime.fromUtc(CairoTime.parseUtc(freeSlotUtc)),
        );
    final day = choice.dayFrom(CairoTime.today());

    Future<void> pickTime() async {
      final next = await HomePlayTimeSheetWidget.show(context, initial: choice);
      if (next != null) picked.value = next;
    }

    return ClipRect(
      child: Stack(
        children: [
          Container(
            height: 142.h - (70.h * collapse),
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.brandNavy,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(26.r),
              ),
            ),
            padding: EdgeInsetsDirectional.fromSTEB(20.w, 8.h, 20.w, 0),
            child: Opacity(
              opacity: 1 - collapse,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'home.play_prompt'.tr(context: context),
                    style: AppTextStyles.font22Bold.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                  hSpace(4),
                  Text(
                    'home.hero_subtitle'.tr(context: context),
                    style: AppTextStyles.font12Regular.copyWith(
                      color: AppColors.onNavyMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          PositionedDirectional(
            top: 0,
            end: 20.w,
            child: Opacity(
              opacity: 1 - collapse,
              child: Transform.rotate(
                angle: -0.244346,
                child: SvgPicture.asset(
                  AppAssets.homeSoccerBall,
                  width: 74.r,
                  height: 74.r,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: 76.h * (1 - collapse),
            start: 12.w,
            end: 12.w,
            child: IgnorePointer(
              ignoring: collapse > 0.7,
              child: Opacity(
                opacity: 1 - collapse,
                child: Transform.scale(
                  scale: reduceMotion ? 1 : 1 - (0.035 * collapse),
                  alignment: AlignmentDirectional.topCenter,
                  child: Container(
                    padding: EdgeInsets.all(12.r),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(20.r),
                      boxShadow: AppShadows.card,
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: HomeHeroPillWidget(
                                title: 'home.play_day'.tr(context: context),
                                label: CairoTime.dayLabel(
                                  day,
                                  lang,
                                  today: 'home.today'.tr(context: context),
                                  tomorrow: 'home.tomorrow'.tr(
                                    context: context,
                                  ),
                                ),
                                onTap: pickTime,
                              ),
                            ),
                            Expanded(
                              child: HomeHeroPillWidget(
                                title: 'home.play_hour'.tr(context: context),
                                label: CairoTime.clockLabel(choice.hour, lang),
                                onTap: pickTime,
                              ),
                            ),
                            Expanded(
                              child: HomeHeroPillWidget(
                                title: 'home.pitch_size'.tr(context: context),
                                label: 'home.all_sizes'.tr(context: context),
                                onTap: () => MainShellScopeWidget.switchTab(
                                  context,
                                  MainShellScopeWidget.exploreTab,
                                ),
                              ),
                            ),
                          ],
                        ),
                        hSpace(10),
                        CustomButton(
                          text: 'home.search_pitch'.tr(context: context),
                          icon: Icon(
                            AppIcons.search,
                            size: 18.r,
                            color: AppColors.white,
                          ),
                          height: 44.h,
                          borderRadius: 12,
                          boxShadow: AppShadows.redGlow,
                          textStyle: AppTextStyles.font16Bold.copyWith(
                            color: AppColors.white,
                          ),
                          onTap: () {
                            final current = choice.onDay(
                              choice.dayOffset,
                              CairoTime.now(),
                            );
                            if (picked.value != null) picked.value = current;
                            usualHour.value = current.hour;
                            SharedPrefHelper.setData(
                              usualHourKey,
                              current.hour.toString(),
                            ).ignore();
                            MainShellScopeWidget.openExplore(
                              context,
                              ExploreFilterModel(
                                day: current.dayFrom(CairoTime.today()),
                                startHour: current.hour,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: 8.h,
            start: 12.w,
            end: 12.w,
            child: IgnorePointer(
              ignoring: collapse < 0.88,
              child: Opacity(
                opacity: collapse,
                child: Material(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  child: InkWell(
                    onTap: pickTime,
                    borderRadius: BorderRadius.circular(16.r),
                    child: Container(
                      height: 56.h,
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: 14.w,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.r),
                        border: const Border.fromBorderSide(
                          BorderSide(color: AppColors.borderCard),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            AppIcons.searchRounded,
                            color: AppColors.brandNavy,
                            size: 20.r,
                          ),
                          vSpace(10),
                          Expanded(
                            child: Text(
                              '${CairoTime.dayLabel(
                                day,
                                lang,
                                today: 'home.today'.tr(context: context),
                                tomorrow: 'home.tomorrow'.tr(context: context),
                              )} · ${CairoTime.clockLabel(choice.hour, lang)} · ${'home.all_sizes'.tr(context: context)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.font13SemiBold.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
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

  /// The earliest of the venues' next free slots (ISO UTC strings).
  static String? _earliest(Iterable<String?> slots) {
    String? best;
    DateTime? bestAt;
    for (final slot in slots) {
      if (slot == null) continue;
      final at = DateTime.tryParse(slot);
      if (at == null) continue;
      if (bestAt == null || at.isBefore(bestAt)) {
        best = slot;
        bestAt = at;
      }
    }
    return best;
  }
}

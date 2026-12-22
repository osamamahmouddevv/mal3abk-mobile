import '../../../../core/widgets/load_more_footer_widget.dart';
import 'explore_featured_bloc_builder.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/state_switcher_widget.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/utils/cairo_time.dart';
import '../../../../core/widgets/app_top_snack_bar.dart';
import '../../../../core/widgets/custom_state_widget.dart';
import '../../../../core/widgets/fade_slide_in_widget.dart';
import '../../../../core/widgets/pitch_card_skeleton_widget.dart';
import '../../../../core/widgets/pitch_card_widget.dart';
import '../../data/models/explore_venue_card_model.dart';
import '../cubit/explore_list_cubit.dart';
import '../cubit/explore_list_state.dart';
import '../cubit/favorite_toggle_cubit.dart';
import '../cubit/favorite_toggle_state.dart';
import 'explore_suggestions_widget.dart';
import 'venue_offer_text.dart';
import '../../../../core/animations/ball_refresh_indicator.dart';
import '../../../../core/styles/app_icons.dart';

class ExploreListBlocBuilder extends StatelessWidget {
  const ExploreListBlocBuilder({required this.onSlotTap, super.key});

  final ValueChanged<ExploreVenueCardModel> onSlotTap;

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode;

    String specs(ExploreVenueCardModel item) => [
      if (item.pitchTypes.isNotEmpty)
        item.pitchTypes.join(' · ')
      else
        item.area,
      if (item.distanceKm case final km?)
        'explore.distance_km'.tr(
          context: context,
          namedArgs: {
            'dist': lang == 'ar'
                ? km.toStringAsFixed(1).toArabicDigits()
                : km.toStringAsFixed(1),
          },
        ),
    ].join(' · ');

    return BlocListener<FavoriteToggleCubit, FavoriteToggleState>(
      listenWhen: (_, current) => current.failure != null,
      listener: (context, state) => AppTopSnackBar.showError(
        context,
        state.failure!.tr(context: context),
      ),
      child: BlocBuilder<ExploreListCubit, ExploreListState>(
        builder: (context, state) => StateSwitcherWidget(
          stateKey: state.runtimeType,
          child: switch (state) {
            ExploreListSuccess(:final result) when result.items.isEmpty =>
              CustomStateWidget(
                icon: const Icon(AppIcons.searchOffRounded, size: 48),
                title: 'explore.no_results_title'.tr(context: context),
                description: 'explore.no_results_desc'.tr(context: context),
                footer: ExploreSuggestionsWidget(
                  suggestions: result.suggestions,
                ),
              ),
            ExploreListSuccess(:final result) =>
              BlocBuilder<FavoriteToggleCubit, FavoriteToggleState>(
                builder: (context, _) {
                  final favorites = context.read<FavoriteToggleCubit>();
                  final cubit = context.read<ExploreListCubit>();
                  return BallRefreshIndicator(
                    onRefresh: cubit.fetchVenues,
                    // Near the end of the list, the next 10 venues load.
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (scroll) {
                        if (result.hasMore &&
                            scroll.metrics.extentAfter < 300) {
                          cubit.loadMore();
                        }
                        return false;
                      },
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: EdgeInsets.fromLTRB(
                          16.w,
                          16.h,
                          16.w,
                          16.h + MediaQuery.paddingOf(context).bottom,
                        ),
                        // Promoted venues lead the list (they hide when there are
                        // none); a spinner closes it while more are on the way.
                        itemCount:
                            result.items.length + 1 + (result.hasMore ? 1 : 0),
                        separatorBuilder: (_, index) =>
                            index == 0 ? const SizedBox.shrink() : hSpace(12),
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return const ExploreFeaturedBlocBuilder();
                          }
                          if (index > result.items.length) {
                            return LoadMoreFooterWidget(
                              onVisible: cubit.loadMore,
                            );
                          }
                          final item = result.items[index - 1];
                          final next = item.nextAvailableStartUtc;
                          final offer = item.offer;
                          final after = offer?.fromHourlyPriceAfter;
                          String egp(double v) => 'common.price_egp'.tr(
                            context: context,
                            args: [v.round().toLocalizedDigits(lang)],
                          );
                          return FadeSlideInWidget(
                            index: index - 1,
                            child: PitchCardWidget(
                              name: item.name,
                              specs: specs(item),
                              pricePerHour: item.fromHourlyPrice == null
                                  ? ''
                                  : egp(after ?? item.fromHourlyPrice!),
                              oldPricePerHour:
                                  after != null &&
                                      item.fromHourlyPrice != null &&
                                      after < item.fromHourlyPrice!
                                  ? egp(item.fromHourlyPrice!)
                                  : null,
                              offerLabel: offer?.label(context),
                              noPriceText: 'explore.offer.price_on_booking'.tr(
                                context: context,
                              ),
                              imageUrl: item.coverPhotoUrl,
                              isFavorite: favorites.isFavorite(
                                item.venueId,
                                loaded: item.isFavorite,
                              ),
                              onFavoriteTap: () {
                                HapticFeedback.lightImpact();
                                favorites.toggle(
                                  item.venueId,
                                  loaded: item.isFavorite,
                                );
                              },
                              availableSlots: [
                                if (next != null)
                                  CairoTime.dayAndTime(
                                    CairoTime.parseUtc(next),
                                    lang,
                                  ),
                              ],
                              onTap: () => Navigator.of(context).pushNamed(
                                AppRoutes.venueProfile,
                                arguments: item.venueId,
                              ),
                              onSlotTap: (_) => onSlotTap(item),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ExploreListError(:final message) => CustomStateWidget(
              title: message.tr(context: context),
              description: '',
              actionText: 'common.retry'.tr(context: context),
              onActionTap: context.read<ExploreListCubit>().fetchVenues,
            ),
            _ => ListView.separated(
              padding: EdgeInsets.fromLTRB(
                16.w,
                16.h,
                16.w,
                16.h + MediaQuery.paddingOf(context).bottom,
              ),
              itemCount: 4,
              separatorBuilder: (_, _) => hSpace(12),
              itemBuilder: (_, _) => const PitchCardSkeletonWidget(),
            ),
          },
        ),
      ),
    );
  }
}

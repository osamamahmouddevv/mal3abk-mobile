import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/animations/app_animations.dart';
import '../../../../core/animations/ball_refresh_indicator.dart';
import '../../../../core/app/app_spaces.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/widgets/section_header_widget.dart';
import '../../../booking/presentation/cubit/my_bookings_cubit.dart';
import '../../../booking/presentation/cubit/my_bookings_tab.dart';
import '../../../chat/presentation/cubit/chat_unread_cubit.dart';
import '../../../main_shell/presentation/widgets/main_shell_scope_widget.dart';
import '../cubit/home_feed_cubit.dart';
import '../cubit/home_team_activity_cubit.dart';
import '../cubit/recently_viewed_cubit.dart';
import '../widgets/home_ads_banner_bloc_builder.dart';
import '../widgets/home_hero_search_sliver_delegate.dart';
import '../widgets/home_location_header_sliver_delegate.dart';
import '../widgets/home_nearby_pitches_bloc_builder.dart';
import '../widgets/home_recently_viewed_bloc_builder.dart';
import '../widgets/home_scroll_reveal_widget.dart';
import '../widgets/home_team_activity_bloc_builder.dart';
import '../widgets/home_upcoming_booking_bloc_builder.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final ScrollController scrollController;
  late final Stopwatch scrollClock;
  double previousOffset = 0;
  int previousScrollMicros = 0;

  @override
  void initState() {
    super.initState();
    scrollController = ScrollController(keepScrollOffset: true);
    scrollClock = Stopwatch()..start();
    scrollController.addListener(handleScroll);
  }

  @override
  void dispose() {
    scrollController.removeListener(handleScroll);
    scrollController.dispose();
    scrollClock.stop();
    super.dispose();
  }

  void handleScroll() {
    if (!scrollController.hasClients || AppAnimations.isReduced(context)) {
      if (mounted) MainShellScopeWidget.setHomeNavVisible(context, true);
      return;
    }

    final nextOffset = scrollController.offset;
    final delta = nextOffset - previousOffset;
    final nowMicros = scrollClock.elapsedMicroseconds;
    final elapsedMicros = nowMicros - previousScrollMicros;
    previousOffset = nextOffset;
    previousScrollMicros = nowMicros;
    if (delta < -0.5) {
      MainShellScopeWidget.setHomeNavVisible(context, true);
      return;
    }
    if (delta <= 0.5 || elapsedMicros <= 0) return;

    final velocity = delta * 1000000 / elapsedMicros;
    if (velocity >= 650) {
      MainShellScopeWidget.setHomeNavVisible(context, false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final padding = EdgeInsets.symmetric(horizontal: 16.w);
    final reduceMotion = AppAnimations.isReduced(context);
    final homeHeaderExtent = 68.h;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.brandNavy,
        body: SafeArea(
          bottom: false,
          child: ColoredBox(
            color: AppColors.pageBackground,
            child: BallRefreshIndicator(
              onRefresh: () => Future.wait([
                context.read<HomeFeedCubit>().fetchFeed(),
                context.read<HomeTeamActivityCubit>().load(),
                context.read<MyBookingsCubit>().load(MyBookingsTab.upcoming),
                context.read<ChatUnreadCubit>().load(),
                context.read<RecentlyViewedCubit>().load(),
              ]),
              child: CustomScrollView(
                key: const PageStorageKey<String>('home-scroll'),
                controller: scrollController,
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: HomeLocationHeaderSliverDelegate(
                      extent: homeHeaderExtent,
                    ),
                  ),
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: HomeHeroSearchSliverDelegate(
                      expandedExtent: 218.h,
                      collapsedExtent: 72.h,
                      reduceMotion: reduceMotion,
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: HomeScrollRevealWidget(
                      controller: scrollController,
                      child: Padding(
                        padding: padding,
                        child: const HomeUpcomingBookingBlocBuilder(),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(child: hSpace(16)),
                  SliverToBoxAdapter(
                    child: HomeNearbyPitchesBlocBuilder(
                      scrollController: scrollController,
                      reduceMotion: reduceMotion,
                    ),
                  ),
                  SliverToBoxAdapter(child: hSpace(20)),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: padding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SectionHeaderWidget(
                            title: 'home.teams_activity'.tr(context: context),
                            actionText: 'home.my_teams'.tr(context: context),
                            onAction: () => MainShellScopeWidget.switchTab(
                              context,
                              MainShellScopeWidget.teamsTab,
                            ),
                          ),
                          hSpace(12),
                          const HomeTeamActivityBlocBuilder(),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: HomeScrollRevealWidget(
                      controller: scrollController,
                      child: const HomeRecentlyViewedBlocBuilder(),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: HomeScrollRevealWidget(
                      controller: scrollController,
                      child: const HomeAdsBannerBlocBuilder(),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: hSpace(16.h + MediaQuery.paddingOf(context).bottom),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

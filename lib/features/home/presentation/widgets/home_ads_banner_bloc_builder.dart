import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_assets.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/utils/media_url.dart';
import '../../../../core/widgets/sponsored_badge_widget.dart';
import '../../../explore/data/models/sponsored_item_model.dart';
import '../../data/models/located_home_feed_model.dart';
import '../cubit/home_feed_cubit.dart';
import '../cubit/home_feed_state.dart';

class HomeAdsBannerBlocBuilder extends StatelessWidget {
  const HomeAdsBannerBlocBuilder({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeFeedCubit, HomeFeedState>(
      builder: (context, state) {
        final items = switch (state) {
          HomeFeedSuccess(located: LocatedHomeFeedModel(:final feed)) =>
            feed.sponsored?.items ?? const <SponsoredItemModel>[],
          _ => const <SponsoredItemModel>[],
        };
        if (items.isEmpty) return const SizedBox.shrink();
        return HomeAdsBanner(items: items);
      },
    );
  }
}

class HomeAdsBanner extends StatefulWidget {
  const HomeAdsBanner({required this.items, super.key});

  final List<SponsoredItemModel> items;

  @override
  State<HomeAdsBanner> createState() => _HomeAdsBannerState();
}

class _HomeAdsBannerState extends State<HomeAdsBanner> {
  late final PageController _controller;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 184.h,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.items.length,
            onPageChanged: (page) => setState(() => _currentPage = page),
            itemBuilder: (context, index) =>
                _HomeAdBannerCard(item: widget.items[index]),
          ),
        ),
        if (widget.items.length > 1) ...[
          hSpace(8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              widget.items.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: EdgeInsets.symmetric(horizontal: 3.w),
                width: index == _currentPage ? 18.w : 6.w,
                height: 6.h,
                decoration: BoxDecoration(
                  color: index == _currentPage
                      ? AppColors.brandRed
                      : AppColors.lightSurfaceDeep,
                  borderRadius: BorderRadius.circular(99.r),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _HomeAdBannerCard extends StatelessWidget {
  const _HomeAdBannerCard({required this.item});

  final SponsoredItemModel item;

  @override
  Widget build(BuildContext context) {
    final venue = item.venue;
    final imageUrl = MediaUrl.resolve(item.imageUrl ?? venue?.coverPhotoUrl);
    final title = item.title.trim().isEmpty
        ? venue?.name ?? 'home.sponsored'.tr(context: context)
        : item.title.trim();
    final area = [
      venue?.area,
      venue?.city,
    ].whereType<String>().where((value) => value.trim().isNotEmpty).join(' · ');

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Material(
        color: AppColors.brandNavy,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(22.r),
        child: InkWell(
          onTap: venue == null
              ? null
              : () => Navigator.of(
                  context,
                ).pushNamed(AppRoutes.venueProfile, arguments: venue.venueId),
          child: Stack(
            fit: StackFit.expand,
            children: [
              imageUrl == null || imageUrl.isEmpty
                  ? SvgPicture.asset(
                      AppAssets.pitchThumbWide,
                      fit: BoxFit.cover,
                    )
                  : CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      memCacheWidth: 1200,
                      errorWidget: (_, _, _) => SvgPicture.asset(
                        AppAssets.pitchThumbWide,
                        fit: BoxFit.cover,
                      ),
                    ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.brandNavy.withValues(alpha: 0.08),
                      AppColors.brandNavy.withValues(alpha: 0.88),
                    ],
                  ),
                ),
              ),
              PositionedDirectional(
                top: 12.h,
                end: 12.w,
                child: SponsoredBadgeWidget(
                  label: 'home.sponsored_badge'.tr(context: context),
                ),
              ),
              PositionedDirectional(
                start: 16.w,
                end: 16.w,
                bottom: 14.h,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: AppTextStyles.font18Bold.copyWith(
                              color: AppColors.white,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (area.isNotEmpty) ...[
                            hSpace(4),
                            Text(
                              area,
                              style: AppTextStyles.font12Regular.copyWith(
                                color: AppColors.onNavyMuted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    vSpace(12),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 9.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brandRed,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        'home.sponsored_cta'.tr(context: context),
                        style: AppTextStyles.font12Bold.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../../../core/app/app_spaces.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/styles/app_shadows.dart';
import '../../../../core/styles/app_text_styles.dart';
import '../../../../core/extensions/app_display_extensions.dart';
import '../../../../core/widgets/venue_thumbnail_widget.dart';
import '../../../explore/data/models/explore_venue_card_model.dart';
import '../cubit/recently_viewed_cubit.dart';

/// Venues the player opened lately, hidden when there are none.
class HomeRecentlyViewedBlocBuilder extends StatelessWidget {
  const HomeRecentlyViewedBlocBuilder({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode;
    final padding = EdgeInsets.symmetric(horizontal: 16.w);
    final cubit = context.read<RecentlyViewedCubit>();

    return BlocBuilder<RecentlyViewedCubit, List<ExploreVenueCardModel>>(
      builder: (context, venues) {
        if (venues.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            hSpace(12),
            Padding(
              padding: padding,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'home.recently_viewed'.tr(context: context),
                  style: AppTextStyles.font18Bold,
                ),
              ),
            ),
            hSpace(10),
            Container(
              height: 82.h,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: padding,
                clipBehavior: Clip.none,
                itemCount: venues.length,
                separatorBuilder: (_, _) => vSpace(12),
                itemBuilder: (context, index) {
                  final venue = venues[index];
                  return Align(
                    alignment: AlignmentDirectional.topStart,
                    child: _RecentlyViewedVenueCard(
                      name: venue.name,
                      imageUrl: venue.coverPhotoUrl,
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
                      onTap: () async {
                        await Navigator.of(context).pushNamed(
                          AppRoutes.venueProfile,
                          arguments: venue.venueId,
                        );
                        await cubit.load();
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RecentlyViewedVenueCard extends StatelessWidget {
  const _RecentlyViewedVenueCard({
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.onTap,
  });

  final String name;
  final String? imageUrl;
  final String price;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22.r);

    return Container(
      width: 164.w,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppShadows.card,
      ),
      child: Material(
        color: AppColors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: AppColors.borderCard),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(10.w, 10.h, 10.w, 10.h),
            child: Row(
              children: [
                VenueThumbnailWidget(
                  imageUrl: imageUrl,
                  size: 48,
                  borderRadius: 13,
                ),
                vSpace(8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: AppTextStyles.font13Bold,
                      ),
                      hSpace(3),
                      if (price.isNotEmpty)
                        Text(
                          'explore.slots.from'.tr(context: context, args: [price]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: AppTextStyles.font11Regular.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

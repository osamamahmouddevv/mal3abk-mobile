import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import '../../../../core/widgets/custom_state_widget.dart';
import '../../../../core/widgets/mal3abak_loading_widget.dart';
import '../../data/models/review_models.dart';
import '../cubit/reviews_cubit.dart';
import '../../../../core/styles/app_icons.dart';

class VenueReviewsScreen extends StatelessWidget {
  const VenueReviewsScreen({required this.venueId, super.key});
  final String venueId;
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<VenueReviewsCubit, VenueReviewsState>(
        builder: (context, state) => switch (state) {
          VenueReviewsSuccess(:final data) when data.items.isEmpty =>
            CustomStateWidget(
              icon: const Icon(AppIcons.starOutlineRounded, size: 48),
              title: 'explore.venue.reviews.empty_title'.tr(context: context),
              description: 'explore.venue.reviews.empty_description'.tr(
                context: context,
              ),
            ),
          VenueReviewsSuccess(:final data) => _ReviewsBody(data: data),
          VenueReviewsError(:final message) => CustomStateWidget(
            title: message.tr(context: context),
            description: '',
            actionText: 'common.retry'.tr(context: context),
            onActionTap: () => context.read<VenueReviewsCubit>().load(venueId),
          ),
          _ => Padding(
            padding: EdgeInsets.symmetric(vertical: 40.h),
            child: const Center(child: Mal3abakLoadingWidget()),
          ),
        },
      );
}

class _ReviewsBody extends StatelessWidget {
  const _ReviewsBody({required this.data});
  final VenueReviewsPageModel data;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const Icon(AppIcons.star, color: Colors.amber),
          const SizedBox(width: 6),
          Text(
            data.average?.toStringAsFixed(1) ?? '—',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(width: 8),
          Text('(${data.count})'),
        ],
      ),
      const SizedBox(height: 16),
      for (final review in data.items)
        Card(
          child: ListTile(
            title: Text(review.playerName),
            subtitle: review.comment == null ? null : Text(review.comment!),
            trailing: Text('${review.rating} ★'),
          ),
        ),
    ],
  );
}

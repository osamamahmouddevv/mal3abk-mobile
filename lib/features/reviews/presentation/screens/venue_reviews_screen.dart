import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/review_models.dart';
import '../cubit/reviews_cubit.dart';

class VenueReviewsScreen extends StatelessWidget {
  const VenueReviewsScreen({required this.venueId, super.key});
  final String venueId;
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<VenueReviewsCubit, VenueReviewsState>(
        builder: (context, state) => switch (state) {
          VenueReviewsSuccess(:final data) => _ReviewsBody(data: data),
          VenueReviewsError(:final message) => Center(child: Text(message)),
          _ => const Center(child: CircularProgressIndicator()),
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
          const Icon(Icons.star, color: Colors.amber),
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
      if (data.items.isEmpty) const Text('لسه مفيش تقييمات منشورة.'),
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

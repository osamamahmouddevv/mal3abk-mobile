import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_result.dart';
import '../../data/repos/reviews_repo.dart';

class SubmitVenueReviewScreen extends StatefulWidget {
  const SubmitVenueReviewScreen({
    required this.venueId,
    required this.bookingId,
    required this.venueName,
    super.key,
  });
  final String venueId;
  final String bookingId;
  final String venueName;
  @override
  State<SubmitVenueReviewScreen> createState() =>
      _SubmitVenueReviewScreenState();
}

class _SubmitVenueReviewScreenState extends State<SubmitVenueReviewScreen> {
  int rating = 0;
  final comment = TextEditingController();
  bool sending = false;
  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('قيّم الملعب')),
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.venueName, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 24),
          const Text('تقييمك يساعد لاعبين تانيين يختاروا صح'),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  onPressed: () => setState(() => rating = i),
                  icon: Icon(
                    i <= rating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 40,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: comment,
            maxLength: 500,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'تعليق (اختياري)',
              border: OutlineInputBorder(),
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: rating == 0 || sending ? null : _submit,
              child: Text(sending ? 'جاري الإرسال...' : 'إرسال التقييم'),
            ),
          ),
        ],
      ),
    ),
  );
  Future<void> _submit() async {
    setState(() => sending = true);
    final result = await context.read<ReviewsRepo>().submitVenueReview(
      venueId: widget.venueId,
      bookingId: widget.bookingId,
      rating: rating,
      comment: comment.text.trim().isEmpty ? null : comment.text.trim(),
    );
    if (!mounted) return;
    switch (result) {
      case Success():
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إرسال تقييمك للمراجعة')),
        );
        Navigator.pop(context, true);
      case ApiFailure(failure: final failure):
        setState(() => sending = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }
}

class ReviewPromptModel {
  const ReviewPromptModel({
    required this.bookingId,
    required this.venueId,
    required this.venueName,
    required this.playedAtUtc,
  });
  final String bookingId;
  final String venueId;
  final String venueName;
  final DateTime playedAtUtc;
  factory ReviewPromptModel.fromJson(Map<String, dynamic> json) =>
      ReviewPromptModel(
        bookingId: json['bookingId'] as String,
        venueId: json['venueId'] as String,
        venueName: json['venueName'] as String,
        playedAtUtc: DateTime.parse(json['playedAtUtc'] as String),
      );
}

class ReviewPromptsModel {
  const ReviewPromptsModel({required this.items, required this.playedCount});
  final List<ReviewPromptModel> items;
  final int playedCount;
  factory ReviewPromptsModel.fromJson(Map<String, dynamic> json) =>
      ReviewPromptsModel(
        items: ((json['items'] as List?) ?? const [])
            .map((e) => ReviewPromptModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        playedCount: (json['playedCount'] as num?)?.toInt() ?? 0,
      );
}

class VenueReviewModel {
  const VenueReviewModel({
    required this.rating,
    required this.playerName,
    this.comment,
  });
  final int rating;
  final String playerName;
  final String? comment;
  factory VenueReviewModel.fromJson(Map<String, dynamic> json) =>
      VenueReviewModel(
        rating: (json['rating'] as num).toInt(),
        playerName: json['playerName'] as String,
        comment: json['comment'] as String?,
      );
}

class VenueReviewsPageModel {
  const VenueReviewsPageModel({
    required this.average,
    required this.count,
    required this.items,
  });

  /// A venue nobody has reviewed yet.
  static const empty = VenueReviewsPageModel(
    average: null,
    count: 0,
    items: [],
  );

  final double? average;
  final int count;
  final List<VenueReviewModel> items;
  factory VenueReviewsPageModel.fromJson(Map<String, dynamic> json) {
    final summary = (json['summary'] as Map<String, dynamic>?) ?? const {};
    return VenueReviewsPageModel(
      average: (summary['average'] as num?)?.toDouble(),
      count: (summary['count'] as num?)?.toInt() ?? 0,
      items: ((json['items'] as List?) ?? const [])
          .map((e) => VenueReviewModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

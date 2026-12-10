import 'package:dio/dio.dart';
import '../../../../core/network/api_constants.dart';
import '../models/review_models.dart';

class ReviewsApiService {
  ReviewsApiService(this._dio);
  final Dio _dio;

  Future<ReviewPromptsModel> getPrompts() async {
    final response = await _dio.get(ApiConstants.reviewPrompts);
    return ReviewPromptsModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<VenueReviewsPageModel> getVenueReviews(String venueId) async {
    final path = ApiConstants.venueReviews.replaceFirst('{venueId}', venueId);
    final response = await _dio.get(path);
    return VenueReviewsPageModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  Future<void> submitVenueReview({
    required String venueId,
    required String bookingId,
    required int rating,
    String? comment,
  }) async {
    final path = ApiConstants.venueReviews.replaceFirst('{venueId}', venueId);
    await _dio.post(
      path,
      data: {'bookingId': bookingId, 'rating': rating, 'comment': comment},
    );
  }

  Future<void> submitAppFeedback({
    required int rating,
    String? message,
    required String platform,
    required String appVersion,
  }) async {
    await _dio.post(
      ApiConstants.submitAppFeedback,
      data: {
        'rating': rating,
        'message': message,
        'platform': platform,
        'appVersion': appVersion,
      },
    );
  }
}

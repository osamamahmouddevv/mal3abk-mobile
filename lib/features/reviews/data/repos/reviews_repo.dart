import '../../../../core/network/api_failure_mapper.dart';
import '../../../../core/network/api_result.dart';
import '../apis/reviews_api_service.dart';
import '../models/review_models.dart';

class ReviewsRepo {
  ReviewsRepo(this._api);
  final ReviewsApiService _api;
  Future<ApiResult<ReviewPromptsModel>> getPrompts() async =>
      _guard(_api.getPrompts);
  Future<ApiResult<VenueReviewsPageModel>> getVenueReviews(String id) async =>
      _guard(() => _api.getVenueReviews(id));
  Future<ApiResult<void>> submitVenueReview({
    required String venueId,
    required String bookingId,
    required int rating,
    String? comment,
  }) async => _guard(
    () => _api.submitVenueReview(
      venueId: venueId,
      bookingId: bookingId,
      rating: rating,
      comment: comment,
    ),
  );
  Future<ApiResult<void>> submitAppFeedback({
    required int rating,
    String? message,
    required String platform,
    required String appVersion,
  }) async => _guard(
    () => _api.submitAppFeedback(
      rating: rating,
      message: message,
      platform: platform,
      appVersion: appVersion,
    ),
  );
  Future<ApiResult<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return ApiResult.success(await call());
    } catch (e, st) {
      return ApiResult.failure(ApiFailureMapper.map(e, st));
    }
  }
}

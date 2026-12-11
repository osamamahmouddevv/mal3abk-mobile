import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_result.dart';
import '../../data/models/review_models.dart';
import '../../data/repos/reviews_repo.dart';

class VenueReviewsCubit extends Cubit<VenueReviewsState> {
  VenueReviewsCubit(this._repo) : super(const VenueReviewsState.initial());
  final ReviewsRepo _repo;
  Future<void> load(String venueId) async {
    emit(const VenueReviewsState.loading());
    final result = await _repo.getVenueReviews(venueId);
    switch (result) {
      case Success(data: final data):
        emit(VenueReviewsState.success(data));
      // A venue the screen already loaded has no review page only where the
      // reviews feature isn't served yet, so that reads as "no reviews yet".
      case ApiFailure(failure: final failure) when failure.statusCode == 404:
        emit(const VenueReviewsState.success(VenueReviewsPageModel.empty));
      case ApiFailure(failure: final failure):
        emit(VenueReviewsState.error(failure.message));
    }
  }
}

sealed class VenueReviewsState {
  const VenueReviewsState();
  const factory VenueReviewsState.initial() = VenueReviewsInitial;
  const factory VenueReviewsState.loading() = VenueReviewsLoading;
  const factory VenueReviewsState.success(VenueReviewsPageModel data) =
      VenueReviewsSuccess;
  const factory VenueReviewsState.error(String message) = VenueReviewsError;
}

class VenueReviewsInitial extends VenueReviewsState {
  const VenueReviewsInitial();
}

class VenueReviewsLoading extends VenueReviewsState {
  const VenueReviewsLoading();
}

class VenueReviewsSuccess extends VenueReviewsState {
  const VenueReviewsSuccess(this.data);
  final VenueReviewsPageModel data;
}

class VenueReviewsError extends VenueReviewsState {
  const VenueReviewsError(this.message);
  final String message;
}

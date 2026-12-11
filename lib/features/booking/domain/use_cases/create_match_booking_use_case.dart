import '../../../../core/network/api_result.dart';
import '../../../matches/domain/repos/matches_repo.dart';
import '../../data/models/create_booking_request_body.dart';
import '../../data/models/create_booking_response_model.dart';
import 'create_booking_use_case.dart';

/// Creates the player's booking and attaches it to the agreed match.
///
/// The match is deliberately not linked until the booking hold succeeds. The
/// same idempotency key is reused when linking fails, so retrying does not
/// create a second booking.
class CreateMatchBookingUseCase {
  CreateMatchBookingUseCase({
    required this.createBookingUseCase,
    required this.matchesRepo,
  });

  final CreateBookingUseCase createBookingUseCase;
  final MatchesRepo matchesRepo;

  Future<ApiResult<CreateBookingResponseModel>> call({
    required String matchId,
    required String teamId,
    required CreateBookingRequestBody body,
    required String idempotencyKey,
  }) async {
    final bookingResult = await createBookingUseCase(
      body: body,
      idempotencyKey: idempotencyKey,
    );

    return bookingResult.when(
      success: (booking) async {
        final linkResult = await matchesRepo.linkMatchBooking(
          matchId,
          teamId: teamId,
          bookingId: booking.bookingId,
        );
        return linkResult.when(
          success: (_) => ApiResult.success(booking),
          failure: ApiResult.failure,
        );
      },
      failure: (failure) => ApiResult.failure(failure),
    );
  }
}

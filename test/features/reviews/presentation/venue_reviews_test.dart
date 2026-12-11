import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/network/api_result.dart';
import 'package:mal3abk/core/network/app_api_failure.dart';
import 'package:mal3abk/features/reviews/data/models/review_models.dart';
import 'package:mal3abk/features/reviews/data/repos/reviews_repo.dart';
import 'package:mal3abk/features/reviews/presentation/cubit/reviews_cubit.dart';
import 'package:mal3abk/features/reviews/presentation/screens/venue_reviews_screen.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/pump_localized.dart';

class _MockReviewsRepo extends Mock implements ReviewsRepo {}

const _venueId = '6f1c2a8e-0000-4000-8000-000000000001';

final _reviewed = VenueReviewsPageModel.fromJson(const {
  'summary': {
    'average': 4.5,
    'count': 2,
    'distribution': [0, 0, 0, 1, 1],
  },
  'items': [
    {'rating': 5, 'playerName': 'Ahmed', 'comment': 'Great grass'},
    {'rating': 4, 'playerName': 'Omar', 'comment': null},
  ],
  'page': 1,
  'pageSize': 20,
  'total': 2,
});

ApiResult<VenueReviewsPageModel> _failure(int statusCode, String key) =>
    ApiResult.failure(AppApiFailure(message: key, statusCode: statusCode));

void main() {
  late _MockReviewsRepo repo;
  late VenueReviewsCubit cubit;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  setUp(() {
    repo = _MockReviewsRepo();
    cubit = VenueReviewsCubit(repo);
  });

  tearDown(() => cubit.close());

  group('VenueReviewsCubit', () {
    test('shows the reviews the API returns', () async {
      when(
        () => repo.getVenueReviews(_venueId),
      ).thenAnswer((_) async => ApiResult.success(_reviewed));

      await cubit.load(_venueId);

      final state = cubit.state as VenueReviewsSuccess;
      expect(state.data.count, 2);
      expect(state.data.items.map((r) => r.playerName), ['Ahmed', 'Omar']);
    });

    test('a 404 reads as a venue with no reviews yet', () async {
      when(
        () => repo.getVenueReviews(_venueId),
      ).thenAnswer((_) async => _failure(404, 'errors.not_found'));

      await cubit.load(_venueId);

      final state = cubit.state as VenueReviewsSuccess;
      expect(state.data.items, isEmpty);
      expect(state.data.count, 0);
    });

    test('other failures stay errors', () async {
      when(
        () => repo.getVenueReviews(_venueId),
      ).thenAnswer((_) async => _failure(500, 'errors.server'));

      await cubit.load(_venueId);

      expect(cubit.state, isA<VenueReviewsError>());
      expect((cubit.state as VenueReviewsError).message, 'errors.server');
    });
  });

  // pumpLocalized mounts the app's localization once per file, so the
  // screen's states are walked through in a single widget test.
  testWidgets('the reviews tab shows an empty state, translated errors with '
      'a retry, and the reviews', (tester) async {
    when(
      () => repo.getVenueReviews(_venueId),
    ).thenAnswer((_) async => _failure(404, 'errors.not_found'));
    await cubit.load(_venueId);

    await pumpLocalized(
      tester,
      BlocProvider.value(
        value: cubit,
        child: const SingleChildScrollView(
          child: VenueReviewsScreen(venueId: _venueId),
        ),
      ),
    );

    // No reviews yet: a friendly empty state, not an error key.
    expect(find.text('لسه مفيش تقييمات'), findsOneWidget);
    expect(find.textContaining('errors.'), findsNothing);

    // Any other failure is translated and offers a retry.
    when(
      () => repo.getVenueReviews(_venueId),
    ).thenAnswer((_) async => _failure(500, 'errors.server'));
    await cubit.load(_venueId);
    await tester.pumpAndSettle();
    expect(find.textContaining('errors.'), findsNothing);
    expect(find.text('إعادة المحاولة'), findsOneWidget);

    // Retrying shows the venue's reviews.
    when(
      () => repo.getVenueReviews(_venueId),
    ).thenAnswer((_) async => ApiResult.success(_reviewed));
    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();
    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('Ahmed'), findsOneWidget);
    expect(find.text('Great grass'), findsOneWidget);
    expect(find.text('Omar'), findsOneWidget);
    expect(find.text('لسه مفيش تقييمات'), findsNothing);
  });
}

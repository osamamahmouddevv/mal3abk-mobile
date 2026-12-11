import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/network/api_result.dart';
import 'package:mal3abk/features/matches/data/models/cancel_match_request_body.dart';
import 'package:mal3abk/features/matches/domain/repos/matches_repo.dart';
import 'package:mal3abk/features/matches/domain/use_cases/cancel_match_use_case.dart';
import 'package:mocktail/mocktail.dart';

class MockMatchesRepo extends Mock implements MatchesRepo {}

void main() {
  setUpAll(() {
    registerFallbackValue(const CancelMatchRequestBody());
  });

  test('cancel match request omits a blank reason', () {
    expect(const CancelMatchRequestBody(reason: '  ').toJson(), isEmpty);
  });

  test(
    'cancel match delegates the caller team and reason to the repo',
    () async {
      final repo = MockMatchesRepo();
      when(
        () => repo.cancelMatch(
          any(),
          teamId: any(named: 'teamId'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => const ApiResult.success(null));

      final result = await CancelMatchUseCase(matchesRepo: repo)(
        'match-1',
        teamId: 'team-1',
        reason: 'اعتذار من الفريق',
      );

      expect(result, isA<Success<void>>());
      final body =
          verify(
                () => repo.cancelMatch(
                  'match-1',
                  teamId: 'team-1',
                  body: captureAny(named: 'body'),
                ),
              ).captured.single
              as CancelMatchRequestBody;
      expect(body.toJson(), {'reason': 'اعتذار من الفريق'});
    },
  );
}

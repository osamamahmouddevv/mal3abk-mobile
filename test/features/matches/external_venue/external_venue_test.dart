import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/core/network/api_result.dart';
import 'package:mal3abk/features/matches/data/models/external_venue_model.dart';
import 'package:mal3abk/features/matches/data/models/match_model.dart';
import 'package:mal3abk/features/matches/data/models/respond_to_challenge_request_body.dart';
import 'package:mal3abk/features/matches/data/models/send_challenge_request_body.dart';
import 'package:mal3abk/features/matches/domain/challenge_venue_choice.dart';
import 'package:mal3abk/features/matches/domain/repos/matches_repo.dart';
import 'package:mal3abk/features/matches/domain/use_cases/respond_to_challenge_use_case.dart';
import 'package:mal3abk/features/matches/domain/use_cases/send_challenge_use_case.dart';
import 'package:mal3abk/features/matches/presentation/cubit/match_result_action.dart';
import 'package:mal3abk/features/matches/presentation/cubit/match_result_cubit.dart';
import 'package:mal3abk/features/matches/presentation/cubit/match_result_state.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/matches_fixtures.dart';

class MockMatchesRepo extends Mock implements MatchesRepo {}

const helwan = ExternalVenueModel(
  name: 'ملعب مركز شباب حلوان',
  latitude: 29.8414,
  longitude: 31.3008,
  phoneNumber: '0225551234',
);

void main() {
  late MockMatchesRepo repo;

  setUpAll(() {
    registerFallbackValue(
      SendChallengeRequestBody(
        challengerTeamId: '',
        challengedTeamId: '',
        proposedDateUtc: testNow,
        durationMinutes: 90,
      ),
    );
    registerFallbackValue(
      const RespondToChallengeRequestBody(
        respondingTeamId: '',
        action: ChallengeResponseAction.accept,
      ),
    );
  });

  setUp(() => repo = MockMatchesRepo());

  group('ExternalVenueModel.normalizePhone', () {
    test('keeps Egyptian mobiles and landlines in national form', () {
      final cases = {
        ' 0115 072-1902 ': '01150721902',
        '+20 100 123 4567': '01001234567',
        '00201201234567': '01201234567',
        '٠١٥٥٥٥١٢٣٤٥': '01555512345',
        '+20 (2) 2555.1234': '0225551234',
        '03 4567890': '034567890',
        '040 1234567': '0401234567',
      };
      cases.forEach(
        (raw, expected) => expect(
          ExternalVenueModel.normalizePhone(raw),
          expected,
          reason: raw,
        ),
      );
    });

    test('rejects numbers that are not Egyptian', () {
      for (final raw in [
        '01301234567',
        '0100123456',
        '+966501234567',
        '0100abc4567',
        '  ',
      ]) {
        expect(ExternalVenueModel.normalizePhone(raw), isNull, reason: raw);
      }
    });
  });

  group('MatchModel', () {
    test(
      'an old server response reads as a match without an outside pitch',
      () {
        final json = testMatch().toJson()
          ..remove('isExternalVenue')
          ..remove('venueBookingStatus');

        final match = MatchModel.fromJson(json);

        expect(match.isExternalVenue, isFalse);
        expect(match.venueBookingStatus, MatchModel.venueBookingNotRequired);
      },
    );

    test('reads the outside pitch and its booking', () {
      final json = testMatch().toJson()
        ..['isExternalVenue'] = true
        ..['externalVenue'] = helwan.toJson()
        ..['venueBookingStatus'] = 'Confirmed';

      final match = MatchModel.fromJson(json);

      expect(match.externalVenue, helwan);
      expect(match.isVenueBooked, isTrue);
    });
  });

  test('sending a challenge keeps the outside pitch', () async {
    when(
      () => repo.sendChallenge(any()),
    ).thenAnswer((_) async => ApiResult.success(testChallenge()));

    await SendChallengeUseCase(matchesRepo: repo, clock: () => testNow)(
      SendChallengeRequestBody(
        challengerTeamId: 'team-1',
        challengedTeamId: otherTeamId,
        proposedDateUtc: testNow.add(const Duration(days: 1)),
        durationMinutes: 90,
        proposedVenueName: helwan.name,
        externalVenue: helwan,
      ),
    );

    final sent =
        verify(() => repo.sendChallenge(captureAny())).captured.single
            as SendChallengeRequestBody;
    expect(sent.externalVenue, helwan);
    expect(sent.toJson()['externalVenue'], helwan);
    expect(sent.proposedVenueId, isNull);
  });

  test(
    'a counter-offer sends the new pitch, or none to keep the current one',
    () async {
      when(
        () => repo.respondToChallenge(any(), any()),
      ).thenAnswer((_) async => ApiResult.success(testChallenge()));
      final useCase = RespondToChallengeUseCase(
        matchesRepo: repo,
        clock: () => testNow,
      );
      final at = testNow.add(const Duration(days: 2));

      await useCase.counterPropose(
        'challenge-1',
        'team-1',
        proposedUtc: at,
        durationMinutes: 90,
        venue: const MalabakVenueChoice(id: 'venue-1', name: 'ملعب النصر'),
      );
      await useCase.counterPropose(
        'challenge-1',
        'team-1',
        proposedUtc: at,
        durationMinutes: 90,
      );

      final bodies = verify(
        () => repo.respondToChallenge('challenge-1', captureAny()),
      ).captured.cast<RespondToChallengeRequestBody>();
      expect(bodies[0].newProposedVenueId, 'venue-1');
      expect(bodies[0].newProposedVenueName, 'ملعب النصر');
      expect(bodies[0].newExternalVenue, isNull);
      expect(bodies[1].toJson().keys, isNot(contains('newProposedVenueId')));
      expect(bodies[1].toJson().keys, isNot(contains('newExternalVenue')));
    },
  );

  test('any member marks the pitch booked, then reopens it', () async {
    final match = testMatch();
    when(
      () => repo.setVenueBooked(
        any(),
        teamId: any(named: 'teamId'),
        booked: any(named: 'booked'),
      ),
    ).thenAnswer((_) async => ApiResult.success(match));
    final cubit = MatchResultCubit(matchesRepo: repo);
    addTearDown(cubit.close);

    await cubit.setVenueBooked('match-1', teamId: otherTeamId, booked: true);
    expect(
      cubit.state,
      MatchResultState.success(match, MatchResultAction.venueBooked),
    );

    await cubit.setVenueBooked('match-1', teamId: otherTeamId, booked: false);
    expect(
      cubit.state,
      MatchResultState.success(match, MatchResultAction.venueReopened),
    );
    verify(
      () => repo.setVenueBooked('match-1', teamId: otherTeamId, booked: false),
    ).called(1);
  });
}

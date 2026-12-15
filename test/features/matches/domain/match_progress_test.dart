import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/features/matches/data/models/external_venue_model.dart';
import 'package:mal3abk/features/matches/data/models/match_model.dart';
import 'package:mal3abk/features/matches/data/models/team_challenge_model.dart';
import 'package:mal3abk/features/matches/domain/match_progress.dart';

import '../../../helpers/matches_fixtures.dart';

const pitch = ExternalVenueModel(
  name: 'ملعب حلوان',
  latitude: 29.84,
  longitude: 31.3,
  phoneNumber: '0225551234',
);

List<(String, ProgressStepState, String?)> shape(List<ProgressStep> steps) => [
  for (final s in steps) (s.title, s.state, s.note),
];

TeamChallengeModel challenge({
  ChallengeStatus status = ChallengeStatus.pending,
  ExternalVenueModel? venue,
}) {
  final base = testChallenge(status: status);
  return TeamChallengeModel(
    id: base.id,
    challengerTeamId: base.challengerTeamId,
    challengerTeamName: base.challengerTeamName,
    challengedTeamId: base.challengedTeamId,
    challengedTeamName: base.challengedTeamName,
    proposedDateUtc: base.proposedDateUtc,
    proposedDurationMinutes: base.proposedDurationMinutes,
    proposedVenueName: venue?.name,
    proposedExternalVenue: venue,
    status: status,
    currentTurnTeamId: base.currentTurnTeamId,
    isMyTurn: base.isMyTurn,
  );
}

MatchModel externalMatch({
  String booking = MatchModel.venueBookingPending,
  String status = MatchModel.scheduled,
  String resultStatus = MatchModel.resultNone,
}) => MatchModel.fromJson(
  testMatch(status: status, resultStatus: resultStatus).toJson()
    ..['isExternalVenue'] = true
    ..['externalVenue'] = pitch.toJson()
    ..['venueBookingStatus'] = booking,
);

void main() {
  group('a challenge', () {
    test('waiting on the other team names them', () {
      final steps = MatchProgress.forChallenge(challenge(), canRespond: false);

      expect(shape(steps), [
        ('sent', ProgressStepState.done, null),
        ('agreed', ProgressStepState.current, 'note_waiting'),
        ('result', ProgressStepState.upcoming, null),
      ]);
      expect(steps[1].noteArgs, ['فريق النجوم']);
    });

    test('a new time from the other team asks us to reply', () {
      final steps = MatchProgress.forChallenge(
        challenge(status: ChallengeStatus.counterProposed),
        canRespond: true,
      );

      expect(steps[1].note, 'note_countered_your_turn');
    });

    test('accepted at an outside pitch moves on to booking it', () {
      final steps = MatchProgress.forChallenge(
        challenge(status: ChallengeStatus.accepted, venue: pitch),
        canRespond: false,
      );

      expect(shape(steps), [
        ('sent', ProgressStepState.done, null),
        ('agreed', ProgressStepState.done, null),
        ('pitch', ProgressStepState.current, 'note_follow_in_match'),
        ('result', ProgressStepState.upcoming, null),
      ]);
    });

    test('declined stops at the agreement step', () {
      final steps = MatchProgress.forChallenge(
        challenge(status: ChallengeStatus.declined),
        canRespond: false,
      );

      expect(steps[1].state, ProgressStepState.failed);
      expect(steps[1].note, 'note_declined');
    });
  });

  group('a match', () {
    test('an unbooked pitch tells members the booking deadline', () {
      final match = externalMatch();
      final steps = MatchProgress.forMatch(
        match,
        isMember: true,
        nowUtc: testNow,
        formatTime: (utc) => utc.hour.toString(),
      );

      expect(shape(steps), [
        ('sent', ProgressStepState.done, null),
        ('agreed', ProgressStepState.done, null),
        ('pitch', ProgressStepState.current, 'note_book_by'),
        ('result', ProgressStepState.upcoming, null),
      ]);
      final deadline = match.scheduledStartUtc.subtract(
        const Duration(hours: 1),
      );
      expect(steps[2].noteArgs, [deadline.hour.toString()]);
    });

    test('a taken hour asks the teams to pick another', () {
      final match = MatchModel.fromJson(
        testMatch().toJson()
          ..['venueId'] = 'venue-1'
          ..['slotTakenAtUtc'] = testNow.toIso8601String(),
      );

      final steps = MatchProgress.forMatch(
        match,
        isMember: true,
        nowUtc: testNow,
      );

      expect(steps[2].state, ProgressStepState.failed);
      expect(steps[2].note, 'note_hour_taken');
    });

    test('an unbooked pitch after the deadline is treated as cancelled', () {
      final match = externalMatch();
      final steps = MatchProgress.forMatch(
        match,
        isMember: true,
        nowUtc: match.scheduledStartUtc,
      );

      expect(steps[2].state, ProgressStepState.failed);
      expect(steps[2].note, 'note_cancelled_not_booked');
      expect(steps[3].state, ProgressStepState.failed);
      expect(steps[3].note, 'note_cancelled_not_booked');
    });

    test('booked and started asks for the result', () {
      final match = externalMatch(booking: MatchModel.venueBookingConfirmed);
      final steps = MatchProgress.forMatch(
        match,
        isMember: true,
        nowUtc: match.scheduledStartUtc.add(const Duration(minutes: 5)),
      );

      expect(steps[2].state, ProgressStepState.done);
      expect(steps[3].note, 'note_enter_result');
    });

    test('a cancelled match says why and who withdrew', () {
      MatchModel cancelled(String kind, {String? by}) => MatchModel.fromJson(
        testMatch(status: MatchModel.cancelled).toJson()
          ..['cancellationKind'] = kind
          ..['cancelledByTeamId'] = by,
      );

      final unbooked = MatchProgress.forMatch(
        cancelled(MatchModel.cancelNotBooked),
        isMember: false,
        nowUtc: testNow,
      );
      final late = MatchProgress.forMatch(
        cancelled(MatchModel.cancelLateWithdrawal, by: otherTeamId),
        isMember: false,
        nowUtc: testNow,
      );

      expect(shape(unbooked), [
        ('sent', ProgressStepState.done, null),
        ('agreed', ProgressStepState.done, null),
        ('pitch', ProgressStepState.failed, 'note_cancelled_not_booked'),
        ('result', ProgressStepState.upcoming, null),
      ]);
      expect(late[3].note, 'note_cancelled_late');
      expect(late[3].noteArgs, ['فريق الصقور']);
    });

    test('withdrawing within three hours of kick-off is late', () {
      final match = testMatch();

      expect(
        match.isLateToWithdraw(
          match.scheduledStartUtc.subtract(const Duration(hours: 4)),
        ),
        isFalse,
      );
      expect(
        match.isLateToWithdraw(
          match.scheduledStartUtc.subtract(const Duration(hours: 2)),
        ),
        isTrue,
      );
    });
  });
}

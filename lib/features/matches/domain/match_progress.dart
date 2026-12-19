import '../data/models/match_model.dart';
import '../data/models/team_challenge_model.dart';

enum ProgressStepState { done, current, upcoming, failed }

/// One step of a challenge's road to a played match. [title] and [note] are
/// translation keys under `matches.progress`; [noteArgs] fill the note.
class ProgressStep {
  const ProgressStep(
    this.title,
    this.state, {
    this.note,
    this.noteArgs = const [],
  });

  final String title;
  final ProgressStepState state;
  final String? note;
  final List<String> noteArgs;
}

/// Where a challenge or match stands: sent → time agreed → pitch booked → result.
abstract final class MatchProgress {
  static const sent = 'sent';
  static const agreed = 'agreed';
  static const pitch = 'pitch';
  static const result = 'result';

  static List<ProgressStep> forChallenge(
    TeamChallengeModel challenge, {
    required bool canRespond,
  }) {
    final ProgressStep agreedStep;
    switch (challenge.status) {
      case ChallengeStatus.pending:
      case ChallengeStatus.counterProposed:
        final countered = challenge.status == ChallengeStatus.counterProposed;
        agreedStep = ProgressStep(
          agreed,
          ProgressStepState.current,
          note: canRespond
              ? (countered ? 'note_countered_your_turn' : 'note_your_turn')
              : 'note_waiting',
          noteArgs: canRespond ? const [] : [challenge.waitingTeamName],
        );
      case ChallengeStatus.accepted:
        agreedStep = const ProgressStep(agreed, ProgressStepState.done);
      case ChallengeStatus.declined:
        agreedStep = const ProgressStep(
          agreed,
          ProgressStepState.failed,
          note: 'note_declined',
        );
      case ChallengeStatus.cancelled:
        agreedStep = const ProgressStep(
          agreed,
          ProgressStepState.failed,
          note: 'note_cancelled',
        );
      case ChallengeStatus.expired:
        agreedStep = const ProgressStep(
          agreed,
          ProgressStepState.failed,
          note: 'note_expired',
        );
    }
    final accepted = challenge.status == ChallengeStatus.accepted;
    return [
      const ProgressStep(sent, ProgressStepState.done),
      agreedStep,
      if (accepted)
        ProgressStep(
          pitch,
          challenge.isPitchBooked
              ? ProgressStepState.done
              : ProgressStepState.current,
          note: challenge.isPitchBooked ? null : 'note_pitch_pending',
        ),
      const ProgressStep(result, ProgressStepState.upcoming),
    ];
  }

  /// [formatTime] shows the booking deadline (Cairo time in the app).
  static List<ProgressStep> forMatch(
    MatchModel match, {
    required bool isMember,
    required DateTime nowUtc,
    String Function(DateTime utc)? formatTime,
  }) {
    final started = !nowUtc.isBefore(match.scheduledStartUtc);
    final cancelled = match.status == MatchModel.cancelled;
    final booked = match.hasPitchBooked;
    final deadline =
        match.bookingDeadlineUtc ??
        match.scheduledStartUtc.subtract(const Duration(hours: 1));
    final bookingExpired = !booked && !cancelled && !nowUtc.isBefore(deadline);
    final show = formatTime ?? (DateTime utc) => utc.toIso8601String();
    final notBookedArgs = [show(match.scheduledStartUtc), show(deadline)];
    final withdrawingTeam = match.cancelledByTeamId == match.homeTeamId
        ? match.homeTeamName
        : match.awayTeamName;

    final ProgressStep pitchStep;
    if (booked) {
      pitchStep = const ProgressStep(pitch, ProgressStepState.done);
    } else if (cancelled &&
        match.cancellationKind == MatchModel.cancelNotBooked) {
      pitchStep = ProgressStep(
        pitch,
        ProgressStepState.failed,
        note: 'note_cancelled_not_booked',
        noteArgs: notBookedArgs,
      );
    } else if (cancelled) {
      pitchStep = const ProgressStep(pitch, ProgressStepState.upcoming);
    } else if (match.isHourTaken) {
      pitchStep = const ProgressStep(
        pitch,
        ProgressStepState.failed,
        note: 'note_hour_taken',
      );
    } else if (bookingExpired) {
      pitchStep = ProgressStep(
        pitch,
        ProgressStepState.failed,
        note: 'note_cancelled_not_booked',
        noteArgs: notBookedArgs,
      );
    } else {
      pitchStep = ProgressStep(
        pitch,
        ProgressStepState.current,
        note: isMember ? 'note_book_by' : 'note_pitch_pending',
        noteArgs: isMember
            ? [show(deadline), show(match.scheduledStartUtc)]
            : const [],
      );
    }

    final ProgressStep resultStep;
    if (cancelled) {
      resultStep = switch (match.cancellationKind) {
        MatchModel.cancelTeamWithdrew => ProgressStep(
          result,
          ProgressStepState.failed,
          note: 'note_cancelled_withdrew',
          noteArgs: [withdrawingTeam],
        ),
        MatchModel.cancelLateWithdrawal => ProgressStep(
          result,
          ProgressStepState.failed,
          note: 'note_cancelled_late',
          noteArgs: [withdrawingTeam],
        ),
        MatchModel.cancelSlotTaken => const ProgressStep(
          result,
          ProgressStepState.failed,
          note: 'note_cancelled_moved',
        ),
        MatchModel.cancelNotBooked => const ProgressStep(
          result,
          ProgressStepState.upcoming,
        ),
        _ => const ProgressStep(
          result,
          ProgressStepState.failed,
          note: 'note_match_cancelled',
        ),
      };
    } else if (match.status == MatchModel.completed) {
      resultStep = const ProgressStep(result, ProgressStepState.done);
    } else if (match.isDisputed) {
      resultStep = const ProgressStep(
        result,
        ProgressStepState.current,
        note: 'note_disputed',
      );
    } else if (match.isPendingVerification) {
      resultStep = const ProgressStep(
        result,
        ProgressStepState.current,
        note: 'note_verifying',
      );
    } else if (started && booked) {
      resultStep = const ProgressStep(
        result,
        ProgressStepState.current,
        note: 'note_enter_result',
      );
    } else {
      resultStep = const ProgressStep(result, ProgressStepState.upcoming);
    }

    return [
      const ProgressStep(sent, ProgressStepState.done),
      const ProgressStep(agreed, ProgressStepState.done),
      pitchStep,
      resultStep,
    ];
  }
}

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

/// Where a challenge or match stands: sent → time agreed → pitch booked (only
/// for a pitch outside Mal3abk, which the teams book themselves) → result.
abstract final class MatchProgress {
  static const sent = 'sent';
  static const agreed = 'agreed';
  static const pitch = 'pitch';
  static const result = 'result';

  static List<ProgressStep> forChallenge(
    TeamChallengeModel challenge, {
    required bool canRespond,
  }) {
    final external = challenge.proposedExternalVenue != null;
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
      if (external)
        ProgressStep(
          pitch,
          accepted ? ProgressStepState.current : ProgressStepState.upcoming,
          note: accepted ? 'note_follow_in_match' : null,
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
    final bookingExpired = !booked && !cancelled && nowUtc.isAfter(deadline);
    final show = formatTime ?? (DateTime utc) => utc.toIso8601String();
    final withdrawingTeam = match.cancelledByTeamId == match.homeTeamId
        ? match.homeTeamName
        : match.awayTeamName;

    final ProgressStep pitchStep;
    if (booked) {
      pitchStep = const ProgressStep(pitch, ProgressStepState.done);
    } else if (cancelled &&
        match.cancellationKind == MatchModel.cancelNotBooked) {
      pitchStep = const ProgressStep(
        pitch,
        ProgressStepState.failed,
        note: 'note_cancelled_not_booked',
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
      pitchStep = const ProgressStep(
        pitch,
        ProgressStepState.failed,
        note: 'note_cancelled_not_booked',
      );
    } else {
      pitchStep = ProgressStep(
        pitch,
        ProgressStepState.current,
        note: isMember ? 'note_book_by' : 'note_pitch_pending',
        noteArgs: isMember ? [show(deadline)] : const [],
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
    } else if (bookingExpired) {
      resultStep = const ProgressStep(
        result,
        ProgressStepState.failed,
        note: 'note_cancelled_not_booked',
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

import 'package:flutter_test/flutter_test.dart';
import 'package:mal3abk/features/matches/data/models/match_attendance_model.dart';
import 'package:mal3abk/features/matches/data/models/update_match_attendance_request_body.dart';

void main() {
  test(
    'MatchAttendanceSummaryModel parses counts, current status and players',
    () {
      final summary = MatchAttendanceSummaryModel.fromJson({
        'items': [
          {
            'playerId': 'p-1',
            'playerName': 'Ahmed',
            'avatarUrl': 'https://cdn.test/p-1.png',
            'status': 1,
            'updatedAtUtc': '2026-12-13T16:00:00Z',
          },
        ],
        'goingCount': 1,
        'maybeCount': 2,
        'notGoingCount': 0,
        'myStatus': 1,
      });

      expect(summary.totalCount, 3);
      expect(summary.myStatus, MatchAttendanceStatus.going);
      expect(summary.items.single.playerName, 'Ahmed');
      expect(summary.items.single.avatarUrl, contains('p-1.png'));
    },
  );

  test('UpdateMatchAttendanceRequestBody uses the backend status contract', () {
    expect(
      const UpdateMatchAttendanceRequestBody(
        MatchAttendanceStatus.maybe,
      ).toJson(),
      {'status': 2},
    );
  });
}

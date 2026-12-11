import 'package:flutter_test/flutter_test.dart';

import 'package:mal3abk/features/matches/data/models/global_challenge_model.dart';
import 'package:mal3abk/features/matches/data/models/global_challenges_page_model.dart';
import 'package:mal3abk/features/matches/data/models/team_challenge_model.dart';

void main() {
  test('GlobalChallengeModel parses the safe team-pair summary', () {
    final challenge = GlobalChallengeModel.fromJson({
      'id': 'challenge-1',
      'challengerTeamId': 'team-1',
      'challengerTeamName': 'Falcons',
      'challengedTeamId': 'team-2',
      'challengedTeamName': 'Lions',
      'proposedDateUtc': '2026-12-20T18:00:00Z',
      'proposedDurationMinutes': 90,
      'proposedVenueName': 'Nile Arena',
      'status': 3,
      'createdAtUtc': '2026-12-10T12:00:00Z',
    });

    expect(challenge.challengerTeamName, 'Falcons');
    expect(challenge.challengedTeamName, 'Lions');
    expect(challenge.proposedDateUtc.toUtc().hour, 18);
    expect(challenge.proposedVenueName, 'Nile Arena');
    expect(challenge.status, ChallengeStatus.accepted);
  });

  test('GlobalChallengesPageModel reports when another page is available', () {
    const page = GlobalChallengesPageModel(
      items: [],
      totalCount: 41,
      page: 2,
      pageSize: 20,
    );

    expect(page.hasMore, isTrue);
  });
}

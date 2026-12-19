class TeamChallengeOpponent {
  const TeamChallengeOpponent({
    required this.id,
    required this.name,
    required this.city,
    this.rank = 0,
  });

  final String id;
  final String name;
  final String city;
  final int rank;
}

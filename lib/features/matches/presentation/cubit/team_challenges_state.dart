import '../../data/models/team_challenge_model.dart';

sealed class TeamChallengesState {
  const TeamChallengesState();
}

class TeamChallengesInitial extends TeamChallengesState {
  const TeamChallengesInitial();
}

class TeamChallengesLoading extends TeamChallengesState {
  const TeamChallengesLoading();
}

class TeamChallengesSuccess extends TeamChallengesState {
  const TeamChallengesSuccess(this.challenges);

  final List<TeamChallengeModel> challenges;
}

class TeamChallengesError extends TeamChallengesState {
  const TeamChallengesError(this.message);

  final String message;
}

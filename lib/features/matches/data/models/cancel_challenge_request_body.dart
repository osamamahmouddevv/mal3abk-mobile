class CancelChallengeRequestBody {
  const CancelChallengeRequestBody({required this.teamId});

  final String teamId;

  Map<String, dynamic> toJson() => {'teamId': teamId};
}

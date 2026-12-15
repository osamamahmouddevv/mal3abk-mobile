class ChatDirectRoomModel {
  const ChatDirectRoomModel({
    required this.roomId,
    required this.teamId,
    required this.teamName,
    required this.otherTeamId,
    required this.otherTeamName,
  });

  factory ChatDirectRoomModel.fromJson(Map<String, dynamic> json) =>
      ChatDirectRoomModel(
        roomId: json['roomId'] as String,
        teamId: json['teamId'] as String,
        teamName: json['teamName'] as String,
        otherTeamId: json['otherTeamId'] as String,
        otherTeamName: json['otherTeamName'] as String,
      );

  final String roomId;
  final String teamId;
  final String teamName;
  final String otherTeamId;
  final String otherTeamName;
}

class SendChatMessageRequest {
  const SendChatMessageRequest({
    required this.body,
    this.replyToMessageId,
    this.mentionedUserIds = const [],
    this.mentionedTeamIds = const [],
  });

  final String body;
  final String? replyToMessageId;
  final List<String> mentionedUserIds;
  final List<String> mentionedTeamIds;

  Map<String, dynamic> toJson() => {
    'body': body,
    if (replyToMessageId != null) 'replyToMessageId': replyToMessageId,
    if (mentionedUserIds.isNotEmpty) 'mentionedUserIds': mentionedUserIds,
    if (mentionedTeamIds.isNotEmpty) 'mentionedTeamIds': mentionedTeamIds,
  };
}

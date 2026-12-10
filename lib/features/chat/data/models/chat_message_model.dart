class ChatMessageModel {
  const ChatMessageModel({
    required this.id,
    required this.roomId,
    required this.senderUserId,
    this.senderName,
    this.isMine = false,
    required this.body,
    required this.createdAtUtc,
    required this.isDeleted,
    this.replyToMessageId,
    this.mentions = const [],
    this.reactions = const [],
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) =>
      ChatMessageModel(
        id: json['id'] as String,
        roomId: json['roomId'] as String,
        senderUserId: json['senderUserId'] as String,
        senderName: json['senderName'] as String?,
        isMine: json['isMine'] as bool? ?? false,
        body: json['body'] as String,
        createdAtUtc: DateTime.parse(json['createdAtUtc'] as String).toUtc(),
        isDeleted: json['isDeleted'] as bool? ?? false,
        replyToMessageId: json['replyToMessageId'] as String?,
        mentions: (json['mentions'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map((item) => ChatMentionModel.fromJson(item))
            .toList(),
        reactions: (json['reactions'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(ChatReactionModel.fromJson)
            .toList(),
      );

  final String id;
  final String roomId;
  final String senderUserId;
  final String? senderName;
  final bool isMine;
  final String body;
  final DateTime createdAtUtc;
  final bool isDeleted;
  final String? replyToMessageId;
  final List<ChatMentionModel> mentions;
  final List<ChatReactionModel> reactions;

  ChatMessageModel copyWithReactions(List<ChatReactionModel> value) =>
      ChatMessageModel(
        id: id,
        roomId: roomId,
        senderUserId: senderUserId,
        senderName: senderName,
        isMine: isMine,
        body: body,
        createdAtUtc: createdAtUtc,
        isDeleted: isDeleted,
        replyToMessageId: replyToMessageId,
        mentions: mentions,
        reactions: value,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'roomId': roomId,
    'senderUserId': senderUserId,
    'senderName': senderName,
    'isMine': isMine,
    'body': body,
    'createdAtUtc': createdAtUtc.toIso8601String(),
    'isDeleted': isDeleted,
    'replyToMessageId': replyToMessageId,
    'mentions': mentions.map((mention) => mention.toJson()).toList(),
    'reactions': reactions.map((reaction) => reaction.toJson()).toList(),
  };
}

class ChatReactionModel {
  const ChatReactionModel({
    required this.reaction,
    required this.count,
    this.reactedByMe = false,
  });

  factory ChatReactionModel.fromJson(Map<String, dynamic> json) =>
      ChatReactionModel(
        reaction: json['reaction'] as String,
        count: json['count'] as int? ?? 0,
        reactedByMe: json['reactedByMe'] as bool? ?? false,
      );

  final String reaction;
  final int count;
  final bool reactedByMe;

  Map<String, dynamic> toJson() => {
    'reaction': reaction,
    'count': count,
    'reactedByMe': reactedByMe,
  };
}

class ChatMentionModel {
  const ChatMentionModel({required this.targetId, required this.type});

  factory ChatMentionModel.fromJson(Map<String, dynamic> json) =>
      ChatMentionModel(
        targetId: json['targetId'] as String,
        type: json['type'] as String,
      );

  final String targetId;
  final String type;

  Map<String, dynamic> toJson() => {'targetId': targetId, 'type': type};
}

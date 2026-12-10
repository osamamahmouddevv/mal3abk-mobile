import 'chat_message_model.dart';

class ChatMessagePageModel {
  const ChatMessagePageModel({
    required this.items,
    this.nextBeforeUtc,
    this.nextBeforeId,
  });

  factory ChatMessagePageModel.fromJson(Map<String, dynamic> json) =>
      ChatMessagePageModel(
        items: (json['items'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(ChatMessageModel.fromJson)
            .toList(growable: false),
        nextBeforeUtc: json['nextBeforeUtc'] == null
            ? null
            : DateTime.parse(json['nextBeforeUtc'] as String).toUtc(),
        nextBeforeId: json['nextBeforeId'] as String?,
      );

  final List<ChatMessageModel> items;
  final DateTime? nextBeforeUtc;
  final String? nextBeforeId;

  Map<String, dynamic> toJson() => {
    'items': items.map((item) => item.toJson()).toList(growable: false),
    'nextBeforeUtc': nextBeforeUtc?.toIso8601String(),
    'nextBeforeId': nextBeforeId,
  };
}

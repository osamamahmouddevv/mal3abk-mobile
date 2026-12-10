class ReportChatMessageRequest {
  const ReportChatMessageRequest({required this.reason});

  final String reason;

  Map<String, dynamic> toJson() => {'reason': reason};
}

class SupportTicketSummaryModel {
  const SupportTicketSummaryModel({
    required this.id,
    required this.number,
    required this.category,
    required this.priority,
    required this.status,
    required this.subject,
    required this.createdAtUtc,
    required this.lastActivityAtUtc,
  });

  factory SupportTicketSummaryModel.fromJson(Map<String, dynamic> json) {
    return SupportTicketSummaryModel(
      id: json['id'] as String,
      number: json['number'] as String? ?? '',
      category: json['category'] as String? ?? 'Other',
      priority: json['priority'] as String? ?? 'Normal',
      status: json['status'] as String? ?? 'Open',
      subject: json['subject'] as String? ?? '',
      createdAtUtc: DateTime.parse(json['createdAtUtc'] as String),
      lastActivityAtUtc: DateTime.parse(json['lastActivityAtUtc'] as String),
    );
  }

  final String id;
  final String number;
  final String category;
  final String priority;
  final String status;
  final String subject;
  final DateTime createdAtUtc;
  final DateTime lastActivityAtUtc;
}

class SupportTicketMessageModel {
  const SupportTicketMessageModel({
    required this.id,
    required this.authorKind,
    required this.body,
    required this.isInternal,
    required this.createdAtUtc,
  });

  factory SupportTicketMessageModel.fromJson(Map<String, dynamic> json) {
    return SupportTicketMessageModel(
      id: json['id'] as String,
      authorKind: json['authorKind'] as String? ?? 'Requester',
      body: json['body'] as String? ?? '',
      isInternal: json['isInternal'] as bool? ?? false,
      createdAtUtc: DateTime.parse(json['createdAtUtc'] as String),
    );
  }

  final String id;
  final String authorKind;
  final String body;
  final bool isInternal;
  final DateTime createdAtUtc;
}

class SupportTicketDetailModel {
  const SupportTicketDetailModel({
    required this.ticket,
    required this.messages,
    this.resolutionReason,
    this.resolvedAtUtc,
  });

  factory SupportTicketDetailModel.fromJson(Map<String, dynamic> json) {
    return SupportTicketDetailModel(
      ticket: SupportTicketSummaryModel.fromJson(
        json['ticket'] as Map<String, dynamic>,
      ),
      resolutionReason: json['resolutionReason'] as String?,
      resolvedAtUtc: (json['resolvedAtUtc'] as String?) == null
          ? null
          : DateTime.parse(json['resolvedAtUtc'] as String),
      messages: [
        for (final item in (json['messages'] as List<dynamic>? ?? const []))
          SupportTicketMessageModel.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  final SupportTicketSummaryModel ticket;
  final String? resolutionReason;
  final DateTime? resolvedAtUtc;
  final List<SupportTicketMessageModel> messages;
}

class SupportTicketPageModel {
  const SupportTicketPageModel({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
  });

  factory SupportTicketPageModel.fromJson(Map<String, dynamic> json) {
    return SupportTicketPageModel(
      items: [
        for (final item in (json['items'] as List<dynamic>? ?? const []))
          SupportTicketSummaryModel.fromJson(item as Map<String, dynamic>),
      ],
      page: json['page'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 20,
      total: json['total'] as int? ?? 0,
    );
  }

  final List<SupportTicketSummaryModel> items;
  final int page;
  final int pageSize;
  final int total;

  bool get hasMore => page * pageSize < total;
}

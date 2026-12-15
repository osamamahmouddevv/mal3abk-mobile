class MatchAttendanceModel {
  const MatchAttendanceModel({
    required this.playerId,
    required this.playerName,
    this.avatarUrl,
    required this.status,
    required this.updatedAtUtc,
  });

  final String playerId;
  final String playerName;
  final String? avatarUrl;
  final int status;
  final DateTime updatedAtUtc;

  factory MatchAttendanceModel.fromJson(Map<String, dynamic> json) {
    return MatchAttendanceModel(
      playerId: json['playerId'] as String,
      playerName: json['playerName'] as String? ?? 'لاعب',
      avatarUrl: json['avatarUrl'] as String?,
      status: (json['status'] as num?)?.toInt() ?? MatchAttendanceStatus.maybe,
      updatedAtUtc: DateTime.parse(json['updatedAtUtc'] as String),
    );
  }
}

class MatchAttendanceSummaryModel {
  const MatchAttendanceSummaryModel({
    required this.items,
    required this.goingCount,
    required this.maybeCount,
    required this.notGoingCount,
    this.myStatus,
  });

  final List<MatchAttendanceModel> items;
  final int goingCount;
  final int maybeCount;
  final int notGoingCount;
  final int? myStatus;

  factory MatchAttendanceSummaryModel.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>? ?? const []);
    return MatchAttendanceSummaryModel(
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(MatchAttendanceModel.fromJson)
          .toList(growable: false),
      goingCount: (json['goingCount'] as num?)?.toInt() ?? 0,
      maybeCount: (json['maybeCount'] as num?)?.toInt() ?? 0,
      notGoingCount: (json['notGoingCount'] as num?)?.toInt() ?? 0,
      myStatus: (json['myStatus'] as num?)?.toInt(),
    );
  }

  int get totalCount => goingCount + maybeCount + notGoingCount;
}

abstract final class MatchAttendanceStatus {
  static const int going = 1;
  static const int maybe = 2;
  static const int notGoing = 3;
}

class TeamAvailabilityModel {
  const TeamAvailabilityModel({
    required this.teamId,
    required this.fromUtc,
    required this.toUtc,
    required this.durationMinutes,
    required this.busyIntervals,
    required this.availableStartsUtc,
  });

  factory TeamAvailabilityModel.fromJson(Map<String, dynamic> json) =>
      TeamAvailabilityModel(
        teamId: json['teamId'] as String,
        fromUtc: DateTime.parse(json['fromUtc'] as String).toUtc(),
        toUtc: DateTime.parse(json['toUtc'] as String).toUtc(),
        durationMinutes: json['durationMinutes'] as int,
        busyIntervals: (json['busyIntervals'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(TeamBusyIntervalModel.fromJson)
            .toList(growable: false),
        availableStartsUtc:
            (json['availableStartsUtc'] as List<dynamic>? ?? const [])
                .whereType<String>()
                .map((value) => DateTime.parse(value).toUtc())
                .toList(growable: false),
      );

  final String teamId;
  final DateTime fromUtc;
  final DateTime toUtc;
  final int durationMinutes;
  final List<TeamBusyIntervalModel> busyIntervals;
  final List<DateTime> availableStartsUtc;
}

class TeamBusyIntervalModel {
  const TeamBusyIntervalModel({
    required this.startUtc,
    required this.endUtc,
    required this.source,
  });

  factory TeamBusyIntervalModel.fromJson(Map<String, dynamic> json) =>
      TeamBusyIntervalModel(
        startUtc: DateTime.parse(json['startUtc'] as String).toUtc(),
        endUtc: DateTime.parse(json['endUtc'] as String).toUtc(),
        source: json['source'] as String? ?? 'match',
      );

  final DateTime startUtc;
  final DateTime endUtc;
  final String source;
}

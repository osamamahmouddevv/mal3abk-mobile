class TeamNameAvailabilityModel {
  const TeamNameAvailabilityModel({required this.isAvailable, this.reason});

  final bool isAvailable;
  final String? reason;

  factory TeamNameAvailabilityModel.fromJson(Map<String, dynamic> json) =>
      TeamNameAvailabilityModel(
        isAvailable: json['isAvailable'] as bool? ?? false,
        reason: json['reason'] as String?,
      );
}

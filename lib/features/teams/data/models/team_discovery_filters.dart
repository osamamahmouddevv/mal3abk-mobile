class TeamDiscoveryFilters {
  const TeamDiscoveryFilters({
    this.city,
    this.governorate,
    this.district,
    this.minRating,
    this.maxRating,
    this.minAge,
    this.maxAge,
    this.isRecruiting,
    this.isOpenForChallenges,
    this.sortBy,
  });

  final String? city;
  final String? governorate;
  final String? district;
  final double? minRating;
  final double? maxRating;
  final int? minAge;
  final int? maxAge;
  final bool? isRecruiting;
  final bool? isOpenForChallenges;
  final String? sortBy;

  bool get hasValues => [
    city,
    governorate,
    district,
    minRating,
    maxRating,
    minAge,
    maxAge,
    isRecruiting,
    isOpenForChallenges,
    sortBy,
  ].any((value) => value != null);
}

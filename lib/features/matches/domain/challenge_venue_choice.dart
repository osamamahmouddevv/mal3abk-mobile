import '../data/models/external_venue_model.dart';

/// Where a challenge is to be played: agreed later, a pitch on Mal3abk, or
/// one outside it that the teams book by phone.
sealed class ChallengeVenueChoice {
  const ChallengeVenueChoice();

  String? get venueId => null;
  String? get venueName => null;
  ExternalVenueModel? get externalVenue => null;
}

final class VenueToBeAgreed extends ChallengeVenueChoice {
  const VenueToBeAgreed();
}

final class MalabakVenueChoice extends ChallengeVenueChoice {
  const MalabakVenueChoice({required this.id, required this.name});

  final String id;
  final String name;

  @override
  String get venueId => id;

  @override
  String get venueName => name;
}

final class ExternalVenueChoice extends ChallengeVenueChoice {
  const ExternalVenueChoice(this.venue);

  final ExternalVenueModel venue;

  @override
  String get venueName => venue.name;

  @override
  ExternalVenueModel get externalVenue => venue;
}

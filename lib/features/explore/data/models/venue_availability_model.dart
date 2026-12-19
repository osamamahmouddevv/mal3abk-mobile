import 'package:json_annotation/json_annotation.dart';

part 'venue_availability_model.g.dart';

@JsonSerializable()
class SlotModel {
  const SlotModel({
    required this.startUtc,
    required this.endUtc,
    required this.startLocal,
    required this.endLocal,
    required this.state,
    this.price,
  });

  final String startUtc;
  final String endUtc;
  final String startLocal;
  final String endLocal;
  final int state;
  final double? price;

  bool get isAvailable => state == 0;

  factory SlotModel.fromJson(Map<String, dynamic> json) =>
      _$SlotModelFromJson(json);

  Map<String, dynamic> toJson() => _$SlotModelToJson(this);
}

@JsonSerializable()
class PitchSlotsModel {
  const PitchSlotsModel({
    required this.pitchId,
    required this.name,
    required this.slotMinutes,
    required this.incrementMinutes,
    this.slots = const [],
    this.maxDurationMinutes = 180,
  });

  final String pitchId;
  final String name;
  final int slotMinutes;
  final int incrementMinutes;
  final List<SlotModel> slots;
  final int maxDurationMinutes;

  /// Whether [durationMinutes] can be booked from [startSlot] based on the
  /// venue's minimum slot length and every availability interval it spans.
  bool canBookDurationFrom(SlotModel startSlot, int durationMinutes) {
    if (durationMinutes < slotMinutes ||
        durationMinutes > maxDurationMinutes ||
        durationMinutes <= 0 ||
        slotMinutes <= 0 ||
        incrementMinutes <= 0 ||
        durationMinutes % incrementMinutes != 0) {
      return false;
    }

    final requestedStart = DateTime.tryParse(startSlot.startUtc)?.toUtc();
    if (requestedStart == null) return false;
    final availableStart = slots.where((slot) {
      final start = DateTime.tryParse(slot.startUtc)?.toUtc();
      return start != null && start.isAtSameMomentAs(requestedStart);
    }).firstOrNull;
    if (availableStart == null || !availableStart.isAvailable) return false;
    if (durationMinutes == slotMinutes) return true;

    final requestedEnd = requestedStart.add(Duration(minutes: durationMinutes));
    var cursor = requestedStart;
    while (cursor.isBefore(requestedEnd)) {
      final candidate = slots.where((slot) {
        final start = DateTime.tryParse(slot.startUtc)?.toUtc();
        return start != null && start.isAtSameMomentAs(cursor);
      }).firstOrNull;
      if (candidate == null || !candidate.isAvailable) return false;

      final candidateEnd = DateTime.tryParse(candidate.endUtc)?.toUtc();
      if (candidateEnd == null) return false;
      final next = cursor.add(Duration(minutes: incrementMinutes));
      final requiredCoverageEnd = next.isBefore(requestedEnd)
          ? next
          : requestedEnd;
      if (candidateEnd.isBefore(requiredCoverageEnd)) return false;
      cursor = next;
    }

    return true;
  }

  factory PitchSlotsModel.fromJson(Map<String, dynamic> json) =>
      _$PitchSlotsModelFromJson(json);

  Map<String, dynamic> toJson() => _$PitchSlotsModelToJson(this);
}

@JsonSerializable()
class VenueAvailabilityModel {
  const VenueAvailabilityModel({
    required this.venueId,
    required this.businessDate,
    required this.currency,
    this.pitches = const [],
    required this.generatedAtUtc,
    this.nextChangeUtc,
  });

  final String venueId;
  final String businessDate;
  final String currency;
  final List<PitchSlotsModel> pitches;
  final String generatedAtUtc;
  final String? nextChangeUtc;

  factory VenueAvailabilityModel.fromJson(Map<String, dynamic> json) =>
      _$VenueAvailabilityModelFromJson(json);

  Map<String, dynamic> toJson() => _$VenueAvailabilityModelToJson(this);
}

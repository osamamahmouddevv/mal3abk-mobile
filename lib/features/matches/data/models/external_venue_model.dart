import 'package:json_annotation/json_annotation.dart';

part 'external_venue_model.g.dart';

/// A pitch that is not on Mal3abk: the teams call it to book. Only the two
/// teams see its location and number.
@JsonSerializable()
class ExternalVenueModel {
  const ExternalVenueModel({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.phoneNumber,
  });

  static const int minNameLength = 2;
  static const int maxNameLength = 120;
  static const int minPhoneDigits = 7;
  static const int maxPhoneDigits = 15;

  final String name;
  final double latitude;
  final double longitude;
  final String phoneNumber;

  /// Digits with an optional leading `+`, as the server stores it; null when
  /// it can't be a phone number.
  static String? normalizePhone(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final plus = trimmed.startsWith('+');
    final body = plus ? trimmed.substring(1) : trimmed;
    if (RegExp(r'[^0-9 \-.()]').hasMatch(body)) return null;
    final digits = body.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < minPhoneDigits || digits.length > maxPhoneDigits) {
      return null;
    }
    return plus ? '+$digits' : digits;
  }

  Uri get callUri => Uri(scheme: 'tel', path: phoneNumber);

  Uri get mapUri => Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': '$latitude,$longitude',
  });

  factory ExternalVenueModel.fromJson(Map<String, dynamic> json) =>
      _$ExternalVenueModelFromJson(json);

  Map<String, dynamic> toJson() => _$ExternalVenueModelToJson(this);

  @override
  bool operator ==(Object other) =>
      other is ExternalVenueModel &&
      other.name == name &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.phoneNumber == phoneNumber;

  @override
  int get hashCode => Object.hash(name, latitude, longitude, phoneNumber);
}

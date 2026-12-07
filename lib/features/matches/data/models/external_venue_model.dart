import 'package:json_annotation/json_annotation.dart';

import '../../../../core/extensions/app_display_extensions.dart';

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

  /// An Egyptian number in national form: a mobile (01[0125] + 8 digits) or
  /// a landline (02 + 8 digits for Cairo and Giza, 03 + 7 for Alexandria,
  /// 0 + a two-digit area code + 7 elsewhere).
  static final RegExp _egyptianNumber = RegExp(
    r'^0(?:1[0125]\d{8}|2\d{8}|3\d{7}|[4-9]\d{8})$',
  );

  final String name;
  final double latitude;
  final double longitude;
  final String phoneNumber;

  /// The number in national form ("01001234567", "0225551234"), whatever
  /// way it was typed (+20, 0020, spaces, Arabic digits); null when it is not
  /// an Egyptian mobile or landline number.
  static String? normalizePhone(String raw) {
    var digits = raw.trim().toLatinDigits().replaceAll(
      RegExp(r'[\s\-.()]'),
      '',
    );
    if (digits.startsWith('+20')) {
      digits = '0${digits.substring(3)}';
    } else if (digits.startsWith('0020')) {
      digits = '0${digits.substring(4)}';
    } else if (digits.startsWith('20') && digits.length >= 11) {
      digits = '0${digits.substring(2)}';
    }
    return _egyptianNumber.hasMatch(digits) ? digits : null;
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

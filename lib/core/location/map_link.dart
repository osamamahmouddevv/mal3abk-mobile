import 'package:dio/dio.dart';

import 'location_service.dart';

/// A point read from a shared map link, with the place name when the link
/// carries one (Google Maps `/place/<name>/` links do).
class MapLinkPoint {
  const MapLinkPoint(this.point, {this.placeName});

  final GeoPoint point;
  final String? placeName;
}

/// Reads coordinates from what people paste: Google Maps links (full or the
/// short `maps.app.goo.gl` ones WhatsApp shares), OpenStreetMap links, or a
/// bare "lat, lng".
abstract final class MapLink {
  static const _number = r'(-?\d{1,3}(?:\.\d+)?)';
  static final _patterns = [
    RegExp('!3d$_number!4d$_number'),
    RegExp('@$_number,$_number'),
    RegExp('[?&](?:q|query|ll|destination|center)=$_number,\\s*$_number'),
    RegExp('mlat=$_number&mlon=$_number'),
    RegExp('^$_number\\s*[,،\\s]\\s*$_number\$'),
  ];
  static final _shortLink = RegExp(
    r'https?://(?:maps\.app\.goo\.gl|goo\.gl/maps|g\.co/kgs)/\S+',
    caseSensitive: false,
  );
  static final _anyLink = RegExp(r'https?://\S+', caseSensitive: false);

  /// True when [text] holds a link rather than words to search for.
  static bool looksLikeLink(String text) =>
      _anyLink.hasMatch(text) || parse(text) != null;

  /// The point in [text] without any network call; null when there is none.
  static (double, double)? parse(String text) {
    var decoded = text.trim();
    try {
      decoded = Uri.decodeComponent(decoded);
    } catch (_) {}
    for (final p in _patterns) {
      final m = p.firstMatch(decoded);
      if (m == null) continue;
      final lat = double.tryParse(m.group(1)!);
      final lng = double.tryParse(m.group(2)!);
      if (lat != null && lng != null && lat.abs() <= 90 && lng.abs() <= 180) {
        return (lat, lng);
      }
    }
    return null;
  }

  /// Like [parse], but follows a short link's redirects (no cookies or app
  /// headers are sent) to find the point in the full link.
  static Future<MapLinkPoint?> resolve(String text, {Dio? dio}) async {
    final direct = _read(text);
    if (direct != null) return direct;

    final short = _shortLink.firstMatch(text)?.group(0);
    if (short == null) return null;
    final client =
        dio ??
        Dio(
          BaseOptions(
            followRedirects: false,
            validateStatus: (status) => status != null && status < 400,
            connectTimeout: const Duration(seconds: 8),
            receiveTimeout: const Duration(seconds: 8),
          ),
        );
    var url = short;
    try {
      for (var hop = 0; hop < 5; hop++) {
        final response = await client.head<void>(url);
        final next = response.headers.value('location');
        if (next == null) return null;
        url = Uri.parse(url).resolve(next).toString();
        final found = _read(url);
        if (found != null) return found;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  static MapLinkPoint? _read(String text) {
    final point = parse(text);
    if (point == null) return null;
    String? name;
    final place = RegExp(r'/maps/place/([^/@?]+)').firstMatch(text)?.group(1);
    if (place != null) {
      try {
        name = Uri.decodeComponent(place.replaceAll('+', ' ')).trim();
      } catch (_) {}
    }
    return MapLinkPoint(
      GeoPoint(latitude: point.$1, longitude: point.$2),
      placeName: name == null || name.isEmpty ? null : name,
    );
  }
}

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/cinema.dart';
import 'location_service.dart';

/// Finds cinemas near a position using OpenStreetMap's Nominatim search.
/// Free, no API key. Their rules: send a real User-Agent and
/// don't call it too often (we only call it when the user opens the tab).
class CinemaService {
  /// How far to look around the user (about 15 km each side).
  static const double _boxSize = 0.15;

  /// The last cinemas we found, so the booking screen can reuse them
  /// without asking the server again.
  static List<Cinema> lastFound = [];

  static Future<List<Cinema>> getNearbyCinemas(double lat, double lon) async {
    final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'q': 'cinema',
      'format': 'jsonv2',
      // the box to search in: left,top,right,bottom
      'viewbox':
          '${lon - _boxSize},${lat + _boxSize},'
          '${lon + _boxSize},${lat - _boxSize}',
      'bounded': '1', // only results inside the box
      'limit': '40',
      'addressdetails': '1',
      'accept-language': 'en',
    });

    final response = await http
        .get(uri, headers: {'User-Agent': 'CinemaVersal/1.0 (student app)'})
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Map server error ${response.statusCode}');
    }

    final results = jsonDecode(response.body) as List;
    final all = <Cinema>[];

    for (final item in results) {
      // the search also finds things like "Cinema Institute": skip them
      if (item['category'] != 'amenity' || item['type'] != 'cinema') continue;
      final name = item['name'] as String?;
      if (name == null || name.isEmpty) continue;
      final distance = LocationService.distanceKm(
        lat,
        lon,
        double.parse(item['lat']),
        double.parse(item['lon']),
      );
      all.add(Cinema.fromNominatim(item, distance));
    }

    // nearest first
    all.sort((a, b) => a.distanceKm!.compareTo(b.distanceKm!));

    // the same cinema can come twice: keep the nearest one
    final cinemas = <Cinema>[];
    final names = <String>{};
    for (final cinema in all) {
      if (names.add(cinema.name)) cinemas.add(cinema);
    }

    lastFound = cinemas;
    return cinemas;
  }
}

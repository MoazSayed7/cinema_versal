/// A cinema from OpenStreetMap (found near the user by GPS).
class Cinema {
  final String name;
  final double lat;
  final double lon;
  final String? address; // "Talaat Harb Street, Bab al Luq"
  final double? distanceKm; // from the user, null if we don't know

  const Cinema({
    required this.name,
    required this.lat,
    required this.lon,
    this.address,
    this.distanceKm,
  });

  /// One result from the Nominatim search -> Cinema.
  factory Cinema.fromNominatim(Map<String, dynamic> json, double distanceKm) {
    final address = json['address'] as Map<String, dynamic>? ?? {};
    // build a short address from the parts we have
    final parts = [
      address['road'],
      address['suburb'] ?? address['neighbourhood'],
    ].whereType<String>().toList();

    return Cinema(
      name: json['name'] as String,
      lat: double.parse(json['lat'] as String),
      lon: double.parse(json['lon'] as String),
      address: parts.isEmpty ? null : parts.join(', '),
      distanceKm: distanceKm,
    );
  }

  /// "850 m" or "2.4 km"
  String? get distanceText {
    if (distanceKm == null) return null;
    if (distanceKm! < 1) return '${(distanceKm! * 1000).round()} m';
    return '${distanceKm!.toStringAsFixed(1)} km';
  }

  /// Google Maps directions from the user to this cinema.
  String get directionsUrl =>
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lon';
}

/// Backup list for the booking screen when we can't use GPS
/// (location off, no permission, no internet). Real Cairo cinemas.
const List<Cinema> sampleCinemas = [
  Cinema(name: 'Metro Cinema', lat: 30.0516, lon: 31.2413),
  Cinema(name: 'Zawya Cinema', lat: 30.0556, lon: 31.2445),
  Cinema(name: 'Zamalek Cinema', lat: 30.0617, lon: 31.2190),
  Cinema(name: 'Galaxy Cinema', lat: 30.0175, lon: 31.2231),
];

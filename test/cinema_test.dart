// Tests for the Cinema model: reading a Nominatim result and the
// distance text.

import 'package:flutter_test/flutter_test.dart';

import 'package:cinema_versal/models/cinema.dart';
import 'package:cinema_versal/models/movie.dart';
import 'package:cinema_versal/models/showtime.dart';
import 'package:cinema_versal/utils/date_text.dart';
import 'package:cinema_versal/services/location_service.dart';

void main() {
  test('reads a Nominatim search result', () {
    // same shape as a real result from nominatim.openstreetmap.org
    final json = <String, dynamic>{
      'name': 'Metro Cinema',
      'lat': '30.0515672',
      'lon': '31.2413060',
      'category': 'amenity',
      'type': 'cinema',
      'address': {
        'road': 'Talaat Harb Street',
        'neighbourhood': 'Maarouf',
        'suburb': 'Bab al Luq',
        'city': 'Cairo',
      },
    };

    final cinema = Cinema.fromNominatim(json, 1.234);
    expect(cinema.name, 'Metro Cinema');
    expect(cinema.lat, closeTo(30.0516, 0.001));
    expect(cinema.address, 'Talaat Harb Street, Bab al Luq');
    expect(cinema.distanceText, '1.2 km');
    expect(cinema.directionsUrl, contains('destination=30.0515672,31.241306'));
  });

  test('no address parts = no address', () {
    final cinema = Cinema.fromNominatim({
      'name': 'X',
      'lat': '1',
      'lon': '2',
    }, 0.5);
    expect(cinema.address, isNull);
  });

  test('distance text', () {
    Cinema at(double? km) => Cinema(name: 'A', lat: 0, lon: 0, distanceKm: km);
    expect(at(0.85).distanceText, '850 m');
    expect(at(12.345).distanceText, '12.3 km');
    expect(at(null).distanceText, isNull);
  });

  test('every location problem has a message', () {
    for (final problem in LocationProblem.values) {
      expect(LocationException(problem).message, isNotEmpty);
    }
  });

  group('Coming soon movies', () {
    Movie movieOn(String date) => Movie(
      id: 1,
      title: 'T',
      overview: '',
      posterPath: null,
      backdropPath: null,
      rating: 0,
      releaseDate: date,
      genreIds: const [],
    );

    test('a movie out already can be booked from today', () {
      final movie = movieOn('2020-01-01');
      expect(movie.isComingSoon, false);
      expect(bookingDays(from: movie.releaseDay).first, DateText.today());
    });

    test('a coming soon movie is booked from its release day', () {
      final release = DateText.today().add(const Duration(days: 10));
      final movie = movieOn(DateText.forDb(release));
      expect(movie.isComingSoon, true);
      final days = bookingDays(from: movie.releaseDay);
      expect(days.first, release);
      expect(days.length, 5);
    });

    test('no release date = not coming soon', () {
      expect(movieOn('').isComingSoon, false);
    });
  });
}

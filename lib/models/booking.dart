import '../utils/date_text.dart';

/// One ticket booking saved in the "bookings" table.
class Booking {
  final int? id; // null until it is saved (SQLite gives the id)
  final int movieId;
  final String movieTitle;
  final String? posterPath;
  final String cinemaName;
  final String date; // "2026-12-04"
  final String time; // "6:30 PM"
  final List<String> seats; // ["D4", "D5"]

  Booking({
    this.id,
    required this.movieId,
    required this.movieTitle,
    required this.posterPath,
    required this.cinemaName,
    required this.date,
    required this.time,
    required this.seats,
  });

  /// Booking -> row for the database.
  Map<String, Object?> toDbMap() {
    return {
      'id': id,
      'movie_id': movieId,
      'movie_title': movieTitle,
      'poster_path': posterPath,
      'cinema_name': cinemaName,
      'date': date,
      'time': time,
      'seats': seats.join(','), // SQLite has no lists: "D4,D5"
    };
  }

  /// Row from the database -> Booking.
  factory Booking.fromDbMap(Map<String, Object?> row) {
    return Booking(
      id: row['id'] as int,
      movieId: row['movie_id'] as int,
      movieTitle: row['movie_title'] as String,
      posterPath: row['poster_path'] as String?,
      cinemaName: row['cinema_name'] as String,
      date: row['date'] as String,
      time: row['time'] as String,
      seats: (row['seats'] as String).split(','),
    );
  }

  // ----- Helpers used by the UI -----

  String? get posterUrl =>
      posterPath == null ? null : 'https://image.tmdb.org/t/p/w342$posterPath';

  /// "Fri, Dec 4"
  String get dateText {
    final d = DateTime.tryParse(date);
    return d == null ? date : DateText.full(d);
  }

  /// "D4, D5"
  String get seatsText => seats.join(', ');

  /// Short code shown on the ticket, e.g. "CV-0007".
  String get code => 'CV-${(id ?? 0).toString().padLeft(4, '0')}';

  /// True if the show day is before today.
  bool get isPast => date.compareTo(DateText.forDb(DateText.today())) < 0;
}

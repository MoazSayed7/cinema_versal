import '../utils/date_text.dart';

/// One movie from a TMDB list (now playing, upcoming, search...).
class Movie {
  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final double rating; // 0 - 10
  final String releaseDate; // "2026-12-12"
  final List<int> genreIds;

  Movie({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.rating,
    required this.releaseDate,
    required this.genreIds,
  });

  /// Builds a Movie from the JSON that TMDB sends us.
  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'],
      title: json['title'] ?? '',
      overview: json['overview'] ?? '',
      posterPath: json['poster_path'],
      backdropPath: json['backdrop_path'],
      rating: (json['vote_average'] ?? 0).toDouble(),
      releaseDate: json['release_date'] ?? '',
      genreIds: List<int>.from(json['genre_ids'] ?? []),
    );
  }

  // ----- Database (favorites table) -----

  /// Movie -> row for the "favorites" table.
  Map<String, Object?> toDbMap() {
    return {
      'id': id,
      'title': title,
      'overview': overview,
      'poster_path': posterPath,
      'backdrop_path': backdropPath,
      'rating': rating,
      'release_date': releaseDate,
      // SQLite has no lists, so we save "28,18"
      'genre_ids': genreIds.join(','),
    };
  }

  /// Row from the "favorites" table -> Movie.
  factory Movie.fromDbMap(Map<String, Object?> row) {
    final genres = (row['genre_ids'] as String? ?? '')
        .split(',')
        .where((g) => g.isNotEmpty)
        .map(int.parse)
        .toList();
    return Movie(
      id: row['id'] as int,
      title: row['title'] as String,
      overview: row['overview'] as String? ?? '',
      posterPath: row['poster_path'] as String?,
      backdropPath: row['backdrop_path'] as String?,
      rating: (row['rating'] as num? ?? 0).toDouble(),
      releaseDate: row['release_date'] as String? ?? '',
      genreIds: genres,
    );
  }

  // ----- Helpers used by the UI -----

  /// Full poster link, or null if the movie has no poster.
  String? get posterUrl =>
      posterPath == null ? null : 'https://image.tmdb.org/t/p/w500$posterPath';

  /// Full wide image link, or null if the movie has none.
  String? get backdropUrl => backdropPath == null
      ? null
      : 'https://image.tmdb.org/t/p/w780$backdropPath';

  /// "8.1", or "New" when nobody has rated it yet.
  String get ratingText => rating == 0 ? 'New' : rating.toStringAsFixed(1);

  /// "2026" from "2026-12-12".
  /// The release day as a date (null if TMDB has no date).
  DateTime? get releaseDay => DateTime.tryParse(releaseDate);

  /// True if the movie is not in cinemas yet.
  bool get isComingSoon {
    final day = releaseDay;
    return day != null && day.isAfter(DateText.today());
  }

  String get year => releaseDate.length >= 4 ? releaseDate.substring(0, 4) : '';

  /// "Dec 12" from "2026-12-12".
  String get shortDate {
    final date = DateTime.tryParse(releaseDate);
    if (date == null) return 'Soon';
    return DateText.monthDay(date);
  }
}

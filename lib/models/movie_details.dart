import 'cast_member.dart';
import 'movie.dart';

/// Extra info for the details screen (runtime, genres, cast, trailer).
/// We get it from one call: /movie/{id}?append_to_response=credits,videos
class MovieDetails {
  final Movie movie;
  final int runtime; // minutes
  final List<String> genres;
  final List<CastMember> cast;
  final String? trailerKey; // YouTube video id

  MovieDetails({
    required this.movie,
    required this.runtime,
    required this.genres,
    required this.cast,
    required this.trailerKey,
  });

  factory MovieDetails.fromJson(Map<String, dynamic> json) {
    // Genres: [{"id": 28, "name": "Action"}, ...] -> ["Action", ...]
    final genres = <String>[];
    for (final g in json['genres'] ?? []) {
      genres.add(g['name']);
    }

    // First 10 actors only
    final cast = <CastMember>[];
    for (final c in (json['credits']?['cast'] ?? []).take(10)) {
      cast.add(CastMember.fromJson(c));
    }

    // Pick a YouTube trailer, or any YouTube video if there is no trailer
    String? trailerKey;
    for (final v in json['videos']?['results'] ?? []) {
      if (v['site'] != 'YouTube') continue;
      if (v['type'] == 'Trailer') {
        trailerKey = v['key'];
        break;
      }
      trailerKey ??= v['key'];
    }

    return MovieDetails(
      movie: Movie.fromJson(json),
      runtime: json['runtime'] ?? 0,
      genres: genres,
      cast: cast,
      trailerKey: trailerKey,
    );
  }

  /// "2h 39m" from 159 minutes.
  String get runtimeText {
    if (runtime == 0) return '';
    final hours = runtime ~/ 60;
    final minutes = runtime % 60;
    if (hours == 0) return '${minutes}m';
    return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
  }

  /// YouTube link for the trailer button.
  String? get trailerUrl =>
      trailerKey == null ? null : 'https://www.youtube.com/watch?v=$trailerKey';
}

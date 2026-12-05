import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/movie.dart';
import '../models/movie_details.dart';
import '../secret.dart';

/// All the calls to the TMDB API live here.
/// Docs: https://developer.themoviedb.org/reference
class ApiService {
  static const String _baseUrl = 'api.themoviedb.org';

  /// Sends a GET request to TMDB and returns the JSON as a Map.
  /// Throws an Exception if something goes wrong.
  static Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, String> params = const {},
  ]) async {
    final url = Uri.https(_baseUrl, '/3$path', {
      'api_key': tmdbApiKey,
      'language': 'en-US',
      ...params,
    });

    final response = await http.get(url).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('TMDB error ${response.statusCode}');
    }
    return jsonDecode(response.body);
  }

  /// Turns {"results": [...]} into a list of Movies.
  static List<Movie> _moviesFrom(Map<String, dynamic> json) {
    final movies = <Movie>[];
    for (final item in json['results']) {
      movies.add(Movie.fromJson(item));
    }
    return movies;
  }

  /// Movies in cinemas now.
  static Future<List<Movie>> getNowPlaying() async {
    final json = await _get('/movie/now_playing');
    return _moviesFrom(json);
  }

  /// Movies coming to cinemas soon.
  static Future<List<Movie>> getUpcoming() async {
    final json = await _get('/movie/upcoming');
    // TMDB's "upcoming" list also has movies that came out a few days ago,
    // so keep only the ones that are really not out yet, soonest first.
    final movies = _moviesFrom(json).where((m) => m.isComingSoon).toList();
    movies.sort((a, b) => a.releaseDate.compareTo(b.releaseDate));
    return movies;
  }

  /// Popular movies of one genre (for the genre tiles on Search).
  static Future<List<Movie>> getMoviesByGenre(int genreId) async {
    final json = await _get('/discover/movie', {
      'with_genres': '$genreId',
      'sort_by': 'popularity.desc',
    });
    return _moviesFrom(json);
  }

  /// Search movies by title.
  static Future<List<Movie>> searchMovies(String query) async {
    final json = await _get('/search/movie', {'query': query});
    return _moviesFrom(json);
  }

  /// Full details + cast + trailer in one call.
  static Future<MovieDetails> getMovieDetails(int movieId) async {
    final json = await _get('/movie/$movieId', {
      'append_to_response': 'credits,videos',
    });
    return MovieDetails.fromJson(json);
  }
}

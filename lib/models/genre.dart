/// A movie genre. The ids come from TMDB's /genre/movie/list.
class Genre {
  final int id;
  final String name;

  const Genre(this.id, this.name);
}

/// The genres we show in the app (chips on Home, tiles on Search).
const List<Genre> mainGenres = [
  Genre(28, 'Action'),
  Genre(35, 'Comedy'),
  Genre(18, 'Drama'),
  Genre(878, 'Sci-Fi'),
  Genre(27, 'Horror'),
  Genre(16, 'Animation'),
];

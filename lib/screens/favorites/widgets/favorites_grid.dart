import 'package:material_ui/material_ui.dart';

import '../../../models/movie.dart';
import 'favorite_card.dart';

/// Grid of saved movies. The number of columns follows the screen width:
/// 2 on phones, 3-6 on tablets.
class FavoritesGrid extends StatelessWidget {
  final List<Movie> movies;
  final ValueChanged<Movie> onMovieTap;
  final ValueChanged<Movie> onRemove;

  const FavoritesGrid({
    super.key,
    required this.movies,
    required this.onMovieTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder tells us how much width we have
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final columns = (constraints.maxWidth / 180).floor().clamp(2, 6);
        final cardWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;

        // Wrap: each card is as tall as it needs (no overflow with big text)
        return Wrap(
          spacing: gap,
          runSpacing: 20,
          children: [
            for (final movie in movies)
              FavoriteCard(
                movie: movie,
                width: cardWidth,
                onTap: () => onMovieTap(movie),
                onRemove: () => onRemove(movie),
              ),
          ],
        );
      },
    );
  }
}

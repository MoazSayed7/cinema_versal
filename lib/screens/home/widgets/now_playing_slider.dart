import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../models/movie.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../theme/responsive.dart';
import 'now_playing_card.dart';

/// Side-scrolling list of big "Now playing" cards.
/// It waits for the movies (Future) and filters them by genre.
class NowPlayingSlider extends StatelessWidget {
  final Future<List<Movie>> future;
  final int? genreId; // null = all genres
  final ValueChanged<Movie> onMovieTap;
  final VoidCallback onRetry;

  const NowPlayingSlider({
    super.key,
    required this.future,
    required this.genreId,
    required this.onMovieTap,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    // On phones the card is almost full width (you see the next one peeking).
    // On tablets and sideways phones it stops at 420, so several fit.
    final screenWidth = Responsive.width(context);
    final cardWidth = min(screenWidth - 64, 420.0);

    return SizedBox(
      height: 190,
      child: FutureBuilder<List<Movie>>(
        future: future,
        builder: (context, snapshot) {
          // 1. still loading
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.amber),
            );
          }
          // 2. error (no internet, bad key...)
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.wifi_off_rounded,
                    color: AppColors.textFaint,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Couldn't load movies. Check your internet.",
                    style: AppTextStyles.caption,
                  ),
                  TextButton(
                    onPressed: onRetry,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.amber,
                    ),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            );
          }
          // 3. we have the movies
          var movies = snapshot.data!;
          if (genreId != null) {
            movies = movies.where((m) => m.genreIds.contains(genreId)).toList();
          }
          if (movies.isEmpty) {
            return Center(
              child: Text(
                'No movies of this genre in cinemas now',
                style: AppTextStyles.caption,
              ),
            );
          }

          return ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: movies.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final movie = movies[index];
              return NowPlayingCard(
                movie: movie,
                width: cardWidth,
                onTap: () => onMovieTap(movie),
              );
            },
          );
        },
      ),
    );
  }
}

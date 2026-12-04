import 'package:material_ui/material_ui.dart';

import '../../../models/movie.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/movie_image.dart';
import '../../../widgets/movie_rating.dart';

/// Big wide card for one "Now playing" movie, with a Book button.
class NowPlayingCard extends StatelessWidget {
  final Movie movie;
  final double width;
  final VoidCallback onTap;

  const NowPlayingCard({
    super.key,
    required this.movie,
    required this.width,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          width: width,
          child: Stack(
            fit: StackFit.expand,
            children: [
              MovieImage(url: movie.backdropUrl ?? movie.posterUrl),
              // dark strip at the bottom so the text is easy to read
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  color: AppColors.background.withValues(alpha: 0.78),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              movie.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.sectionTitle,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                MovieRating(rating: movie.ratingText),
                                const SizedBox(width: 8),
                                // Flexible: on small phones the year gets
                                // "..." instead of overflowing
                                Flexible(
                                  child: Text(
                                    movie.year,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.caption,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton(
                        onPressed: onTap,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.amber,
                          foregroundColor: AppColors.onAmber,
                          minimumSize: const Size(72, 44),
                        ),
                        child: const Text('Book'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

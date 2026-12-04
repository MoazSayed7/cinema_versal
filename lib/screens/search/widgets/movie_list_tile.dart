import 'package:material_ui/material_ui.dart';

import '../../../models/movie.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/movie_image.dart';
import '../../../widgets/movie_rating.dart';

/// One row in the search results: small poster, title, year, rating.
class MovieListTile extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;

  const MovieListTile({super.key, required this.movie, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            MovieImage(url: movie.posterUrl, width: 48, height: 72, radius: 8),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    movie.year.isEmpty ? 'Unknown year' : movie.year,
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            MovieRating(rating: movie.ratingText),
          ],
        ),
      ),
    );
  }
}

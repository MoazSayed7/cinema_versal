import 'package:material_ui/material_ui.dart';

import '../models/movie.dart';
import '../theme/app_text_styles.dart';
import 'movie_image.dart';

/// Poster with the title and one small line under it.
/// Used in "Coming soon" (and later in Saved).
class PosterCard extends StatelessWidget {
  final Movie movie;
  final String subtitle;
  final double width;
  final VoidCallback onTap;

  const PosterCard({
    super.key,
    required this.movie,
    required this.subtitle,
    required this.onTap,
    this.width = 112,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // posters are 2:3 (width:height)
            MovieImage(
              url: movie.posterUrl,
              width: width,
              height: width * 1.5,
              radius: 14,
            ),
            const SizedBox(height: 8),
            Text(
              movie.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(subtitle, style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}

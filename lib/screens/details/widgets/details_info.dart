import 'package:material_ui/material_ui.dart';

import '../../../models/movie.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/movie_rating.dart';

/// Title + rating badge + runtime + year.
class DetailsInfo extends StatelessWidget {
  final Movie movie;
  final String runtimeText; // "" while loading

  const DetailsInfo({
    super.key,
    required this.movie,
    required this.runtimeText,
  });

  @override
  Widget build(BuildContext context) {
    // "2h 39m · 2026" (skip the parts we don't have)
    final parts = [runtimeText, movie.year].where((p) => p.isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(movie.title, style: AppTextStyles.screenTitle),
        const SizedBox(height: 10),
        Row(
          children: [
            // rating in a soft amber badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.amber.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: MovieRating(rating: movie.ratingText),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                parts.join('  ·  '),
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(fontSize: 13),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Small amber star + rating, e.g. ★ 8.1
class MovieRating extends StatelessWidget {
  final String rating;

  const MovieRating({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 16, color: AppColors.amber),
        const SizedBox(width: 4),
        Text(
          rating,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.amber,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

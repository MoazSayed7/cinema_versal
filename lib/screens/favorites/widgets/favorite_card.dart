import 'package:material_ui/material_ui.dart';

import '../../../models/movie.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/poster_card.dart';
import '../../../widgets/round_icon_button.dart';

/// A saved movie: poster + title, with a heart button to remove it.
class FavoriteCard extends StatelessWidget {
  final Movie movie;
  final double width;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const FavoriteCard({
    super.key,
    required this.movie,
    required this.width,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PosterCard(
          movie: movie,
          width: width,
          subtitle: '★ ${movie.ratingText}  ·  ${movie.year}',
          onTap: onTap,
        ),
        Positioned(
          top: 8,
          right: 8,
          child: RoundIconButton(
            icon: Icons.favorite_rounded,
            iconColor: AppColors.coral,
            tooltip: 'Remove ${movie.title} from saved',
            onTap: onRemove,
          ),
        ),
      ],
    );
  }
}

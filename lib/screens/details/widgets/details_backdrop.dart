import 'package:material_ui/material_ui.dart';

import '../../../models/movie.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/responsive.dart';
import '../../../widgets/movie_image.dart';
import '../../../widgets/round_icon_button.dart';

/// Big picture at the top of the details screen with
/// back button, heart button and play-trailer button.
class DetailsBackdrop extends StatelessWidget {
  final Movie movie;
  final bool isSaved;
  final VoidCallback onBack;
  final VoidCallback onToggleSave;
  final VoidCallback? onPlayTrailer; // null = no trailer, hide the button

  const DetailsBackdrop({
    super.key,
    required this.movie,
    required this.isSaved,
    required this.onBack,
    required this.onToggleSave,
    required this.onPlayTrailer,
  });

  @override
  Widget build(BuildContext context) {
    // 38% of the screen height, but not smaller than 220 or bigger than 380
    final height = (Responsive.height(context) * 0.38).clamp(220.0, 380.0);

    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          MovieImage(url: movie.backdropUrl ?? movie.posterUrl),

          // fade into the page color at the bottom
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.center,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, AppColors.background],
              ),
            ),
          ),

          // back + heart buttons
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RoundIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Back',
                    onTap: onBack,
                  ),
                  const Spacer(),
                  RoundIconButton(
                    icon: isSaved
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    tooltip: isSaved ? 'Remove from saved' : 'Save movie',
                    iconColor: isSaved ? AppColors.coral : AppColors.text,
                    onTap: onToggleSave,
                  ),
                ],
              ),
            ),
          ),

          // play trailer
          if (onPlayTrailer != null)
            Center(
              child: IconButton(
                onPressed: onPlayTrailer,
                tooltip: 'Play trailer',
                icon: const Icon(Icons.play_arrow_rounded, size: 32),
                color: AppColors.background,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.text.withValues(alpha: 0.92),
                  fixedSize: const Size(64, 64),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../models/movie.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/poster_card.dart';

/// Side-scrolling row of posters for "Coming soon".
class ComingSoonRow extends StatelessWidget {
  final Future<List<Movie>> future;
  final int? genreId; // null = all genres
  final ValueChanged<Movie> onMovieTap;

  const ComingSoonRow({
    super.key,
    required this.future,
    required this.genreId,
    required this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Movie>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox(
            height: 120,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.amber),
            ),
          );
        }
        // The "Now playing" section above already shows a "Try again"
        // button, so here we only show a short line.
        if (snapshot.hasError) {
          return _shortMessage("Couldn't load movies");
        }

        var movies = snapshot.data!;
        if (genreId != null) {
          movies = movies.where((m) => m.genreIds.contains(genreId)).toList();
        }
        if (movies.isEmpty) {
          return _shortMessage('No upcoming movies of this genre');
        }

        // A Row inside a horizontal scroll view takes the height of its
        // tallest card, so bigger text never overflows.
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final movie in movies)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: PosterCard(
                    movie: movie,
                    subtitle: movie.shortDate,
                    onTap: () => onMovieTap(movie),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _shortMessage(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Text(text, style: AppTextStyles.caption),
    );
  }
}

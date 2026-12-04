import 'package:material_ui/material_ui.dart';

import '../../../models/movie.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/message_view.dart';
import 'movie_list_tile.dart';

/// Title + list of movies found. Handles loading, error and "nothing found".
class SearchResults extends StatelessWidget {
  final String title;
  final Future<List<Movie>> future;
  final ValueChanged<Movie> onMovieTap;

  const SearchResults({
    super.key,
    required this.title,
    required this.future,
    required this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Movie>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.only(top: 48),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.amber),
            ),
          );
        }
        if (snapshot.hasError) {
          return const MessageView(
            icon: Icons.wifi_off_rounded,
            text: "Couldn't search right now.\nCheck your internet and try again.",
          );
        }

        final movies = snapshot.data!;
        if (movies.isEmpty) {
          return const MessageView(
            icon: Icons.search_off_rounded,
            text: 'No movies found.\nCheck the spelling or try a genre.',
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.sectionTitle),
            const SizedBox(height: 8),
            for (final movie in movies)
              MovieListTile(movie: movie, onTap: () => onMovieTap(movie)),
          ],
        );
      },
    );
  }
}

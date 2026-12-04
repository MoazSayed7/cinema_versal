import 'package:material_ui/material_ui.dart';

import '../../models/movie.dart';
import '../../services/db_helper.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_tabs.dart';
import '../../widgets/message_view.dart';
import '../../widgets/screen_title.dart';
import '../details/details_screen.dart';
import 'widgets/favorites_grid.dart';

/// Saved tab: the movies the user saved with the heart button (from SQLite).
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late Future<List<Movie>> _favorites;

  @override
  void initState() {
    super.initState();
    _favorites = DbHelper.getFavorites();
    // reload when a movie is saved/removed anywhere in the app
    DbHelper.changes.addListener(_reload);
  }

  @override
  void dispose() {
    DbHelper.changes.removeListener(_reload);
    super.dispose();
  }

  void _reload() {
    setState(() {
      _favorites = DbHelper.getFavorites();
    });
  }

  void _openDetails(Movie movie) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailsScreen(movie: movie)),
    );
  }

  Future<void> _remove(Movie movie) async {
    await DbHelper.removeFavorite(movie.id); // the listener reloads the list
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${movie.title} removed'),
          // Undo puts it back
          action: SnackBarAction(
            label: 'Undo',
            textColor: AppColors.amber,
            onPressed: () => DbHelper.addFavorite(movie),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<List<Movie>>(
        future: _favorites,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.amber),
            );
          }
          if (snapshot.hasError) {
            return const MessageView(
              icon: Icons.error_outline_rounded,
              text: "Couldn't open your saved movies.",
            );
          }

          final movies = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              const ScreenTitle(title: 'Saved movies'),
              const SizedBox(height: 6),
              Text(
                '${movies.length} ${movies.length == 1 ? 'movie' : 'movies'}'
                ' · saved on this phone',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 20),
              if (movies.isEmpty)
                MessageView(
                  icon: Icons.favorite_border_rounded,
                  text:
                      'Nothing saved yet.\n'
                      'Tap the heart on any movie and it will wait for you here.',
                  buttonText: 'Browse movies',
                  onButtonTap: () => AppTabs.open(AppTabs.home),
                )
              else
                FavoritesGrid(
                  movies: movies,
                  onMovieTap: _openDetails,
                  onRemove: _remove,
                ),
            ],
          );
        },
      ),
    );
  }
}

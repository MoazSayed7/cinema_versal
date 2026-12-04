import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/movie.dart';
import '../../models/movie_details.dart';
import '../../services/api_service.dart';
import '../../services/db_helper.dart';
import '../../theme/app_colors.dart';
import '../../widgets/max_width_box.dart';
import '../../widgets/tmdb_credit.dart';
import '../booking/booking_screen.dart';
import 'widgets/book_bar.dart';
import 'widgets/cast_list.dart';
import 'widgets/details_backdrop.dart';
import 'widgets/details_info.dart';
import 'widgets/genre_tags.dart';
import 'widgets/story_section.dart';

/// Movie details: picture, info, story, cast, trailer and "Book tickets".
class DetailsScreen extends StatefulWidget {
  final Movie movie;

  const DetailsScreen({super.key, required this.movie});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  late Future<MovieDetails> _details;

  bool _isSaved = false; // is this movie in the favorites table?

  @override
  void initState() {
    super.initState();
    _details = ApiService.getMovieDetails(widget.movie.id);
    _loadSaved();
  }

  /// Reads from the database if the movie is already saved.
  Future<void> _loadSaved() async {
    try {
      final saved = await DbHelper.isFavorite(widget.movie.id);
      if (mounted) setState(() => _isSaved = saved);
    } catch (e) {
      // database not available: the heart just stays empty
    }
  }

  /// Heart button: save or remove the movie in the database.
  Future<void> _toggleSaved() async {
    try {
      if (_isSaved) {
        await DbHelper.removeFavorite(widget.movie.id);
      } else {
        await DbHelper.addFavorite(widget.movie);
      }
      if (!mounted) return;
      setState(() => _isSaved = !_isSaved);
      _showMessage(_isSaved ? 'Saved to your list' : 'Removed from your list');
    } catch (e) {
      _showMessage("Couldn't save. Please try again.");
    }
  }

  void _openBooking() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingScreen(movie: widget.movie),
      ),
    );
  }

  Future<void> _openTrailer(String url) async {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication, // YouTube app or browser
    );
    if (!opened && mounted) {
      _showMessage("Couldn't open the trailer");
    }
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;

    return Scaffold(
      bottomNavigationBar: BookBar(
        onBook: _openBooking,
        label: widget.movie.isComingSoon
            ? 'Pre-book · opens ${widget.movie.shortDate}'
            : 'Book tickets',
      ),
      body: FutureBuilder<MovieDetails>(
        future: _details,
        builder: (context, snapshot) {
          // We show the basic info right away (we already have it),
          // and the extra details (runtime, genres, cast) when they arrive.
          final details = snapshot.data;
          final isLoading = snapshot.connectionState != ConnectionState.done;
          final trailerUrl = details?.trailerUrl;

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              DetailsBackdrop(
                movie: movie,
                isSaved: _isSaved,
                onBack: () => Navigator.pop(context),
                onToggleSave: _toggleSaved,
                onPlayTrailer: trailerUrl == null
                    ? null
                    : () => _openTrailer(trailerUrl),
              ),
              MaxWidthBox(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DetailsInfo(
                        movie: movie,
                        runtimeText: details?.runtimeText ?? '',
                      ),
                      if (details != null && details.genres.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        GenreTags(genres: details.genres),
                      ],
                      const SizedBox(height: 20),
                      StorySection(overview: movie.overview),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              if (isLoading)
                const Center(
                  child: CircularProgressIndicator(color: AppColors.amber),
                ),
              if (details != null && details.cast.isNotEmpty)
                CastList(cast: details.cast),
              const TmdbCredit(),
            ],
          );
        },
      ),
    );
  }
}

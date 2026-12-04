import 'package:material_ui/material_ui.dart';

import '../../models/movie.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_tabs.dart';
import '../../widgets/screen_title.dart';
import '../../widgets/section_header.dart';
import '../../widgets/tmdb_credit.dart';
import '../details/details_screen.dart';
import 'widgets/coming_soon_row.dart';
import 'widgets/genre_chips.dart';
import 'widgets/home_header.dart';
import 'widgets/now_playing_slider.dart';

/// Home tab: genres, "Now playing" and "Coming soon".
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Movie>> _nowPlaying;
  late Future<List<Movie>> _upcoming;
  int? _genreId; // null = "All"

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  void _loadMovies() {
    _nowPlaying = ApiService.getNowPlaying();
    _upcoming = ApiService.getUpcoming();

    // A section that is still off screen (e.g. phone sideways) doesn't
    // listen to its request yet. These lines "handle" the error early so it
    // is never reported as uncaught - the section still shows the error
    // message when the user scrolls to it.
    _nowPlaying.catchError((e) => <Movie>[]);
    _upcoming.catchError((e) => <Movie>[]);
  }

  /// Pull down to refresh, or the "Try again" button.
  Future<void> _refresh() async {
    setState(() {
      _loadMovies();
    });
    try {
      await _nowPlaying;
    } catch (e) {
      // the error is shown inside the "Now playing" section
    }
  }

  void _openDetails(Movie movie) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailsScreen(movie: movie)),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.amber,
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.only(top: 16),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HomeHeader(
                    onLocationTap: () => AppTabs.open(AppTabs.cinemas),
                    onSearchTap: () => AppTabs.open(AppTabs.search),
                  ),
                  const SizedBox(height: 24),
                  ScreenTitle(
                    title: "What's on tonight?",
                    subtitle: _greeting(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            GenreChips(
              selectedId: _genreId,
              onSelected: (id) => setState(() => _genreId = id),
            ),
            const SizedBox(height: 24),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: SectionHeader(title: 'Now playing'),
            ),
            const SizedBox(height: 12),
            NowPlayingSlider(
              future: _nowPlaying,
              genreId: _genreId,
              onMovieTap: _openDetails,
              onRetry: _refresh,
            ),
            const SizedBox(height: 28),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: SectionHeader(title: 'Coming soon'),
            ),
            const SizedBox(height: 12),
            ComingSoonRow(
              future: _upcoming,
              genreId: _genreId,
              onMovieTap: _openDetails,
            ),
            const TmdbCredit(),
          ],
        ),
      ),
    );
  }
}

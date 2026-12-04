import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../models/genre.dart';
import '../../models/movie.dart';
import '../../services/api_service.dart';
import '../../widgets/max_width_box.dart';
import '../../widgets/screen_title.dart';
import '../details/details_screen.dart';
import 'widgets/genre_grid.dart';
import 'widgets/search_field.dart';
import 'widgets/search_results.dart';

/// Search tab: search by title, or browse by genre.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _typingTimer; // waits until the user stops typing

  // null = nothing searched yet, so we show the genre grid
  Future<List<Movie>>? _results;
  String _resultsTitle = '';

  @override
  void dispose() {
    _controller.dispose();
    _typingTimer?.cancel();
    super.dispose();
  }

  /// Search while typing, but only after a short pause,
  /// so we don't call the API for every letter.
  void _onTyping(String text) {
    _typingTimer?.cancel();
    if (text.trim().isEmpty) {
      setState(() => _results = null); // back to the genres
      return;
    }
    if (text.trim().length < 2) return;
    _typingTimer = Timer(
      const Duration(milliseconds: 500),
      () => _search(text),
    );
  }

  void _search(String text) {
    _typingTimer?.cancel();
    final query = text.trim();
    if (query.isEmpty || !mounted) return;
    setState(() {
      _results = ApiService.searchMovies(query);
      _resultsTitle = 'Results for "$query"';
    });
  }

  void _showGenre(Genre genre) {
    _typingTimer?.cancel();
    _controller.clear();
    setState(() {
      _results = ApiService.getMoviesByGenre(genre.id);
      _resultsTitle = 'Popular ${genre.name}';
    });
  }

  void _clear() {
    _typingTimer?.cancel();
    _controller.clear();
    setState(() {
      _results = null;
    });
  }

  void _openDetails(Movie movie) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailsScreen(movie: movie)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: MaxWidthBox(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          // hide the keyboard when the user scrolls the results
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            const ScreenTitle(title: 'Search'),
            const SizedBox(height: 20),
            SearchField(
              controller: _controller,
              onSearch: _search,
              onChanged: _onTyping,
              onClear: _clear,
            ),
            const SizedBox(height: 24),
            if (_results == null)
              GenreGrid(onGenreTap: _showGenre)
            else
              SearchResults(
                title: _resultsTitle,
                future: _results!,
                onMovieTap: _openDetails,
              ),
          ],
        ),
      ),
    );
  }
}

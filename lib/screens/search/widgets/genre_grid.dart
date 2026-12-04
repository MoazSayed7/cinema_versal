import 'package:material_ui/material_ui.dart';

import '../../../models/genre.dart';
import '../../../theme/app_text_styles.dart';
import 'genre_tile.dart';

/// "Browse by genre" with 2 columns of colored tiles.
/// Shown when the search box is empty, so the screen is never blank.
class GenreGrid extends StatelessWidget {
  final ValueChanged<Genre> onGenreTap;

  const GenreGrid({super.key, required this.onGenreTap});

  // Soft, dark colors (one per genre, same order as mainGenres)
  static const List<Color> _colors = [
    Color(0xFF4A2F2E),
    Color(0xFF4A4230),
    Color(0xFF3D2F45),
    Color(0xFF2E3F4A),
    Color(0xFF2B2E3A),
    Color(0xFF2E4236),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Browse by genre', style: AppTextStyles.sectionTitle),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true, // the grid is inside another scroll view
          physics: const NeverScrollableScrollPhysics(),
          itemCount: mainGenres.length,
          // Each tile is at most 260 wide: 2 columns on phones,
          // 3 or more on tablets.
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 260,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            mainAxisExtent: 64, // tile height
          ),
          itemBuilder: (context, index) {
            final genre = mainGenres[index];
            return GenreTile(
              name: genre.name,
              color: _colors[index % _colors.length],
              onTap: () => onGenreTap(genre),
            );
          },
        ),
      ],
    );
  }
}

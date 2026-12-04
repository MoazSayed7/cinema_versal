import 'package:material_ui/material_ui.dart';

import '../../../models/cinema.dart';
import '../../../theme/app_text_styles.dart';
import 'cinema_tile.dart';

/// "12 cinemas around you" + the list of cinema tiles (nearest first).
class CinemaList extends StatelessWidget {
  final List<Cinema> cinemas;
  final int? selectedIndex;
  final ValueChanged<int> onSelect;
  final ValueChanged<Cinema> onDirections;
  final EdgeInsets padding;

  const CinemaList({
    super.key,
    required this.cinemas,
    required this.selectedIndex,
    required this.onSelect,
    required this.onDirections,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: padding,
      children: [
        Text(
          cinemas.isEmpty
              ? 'No cinemas found within 15 km.'
              : '${cinemas.length} '
                    '${cinemas.length == 1 ? 'cinema' : 'cinemas'} around you'
                    ' · nearest first',
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: 12),
        for (int i = 0; i < cinemas.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: CinemaTile(
              cinema: cinemas[i],
              number: i + 1,
              selected: selectedIndex == i,
              onTap: () => onSelect(i),
              onDirections: () => onDirections(cinemas[i]),
            ),
          ),
      ],
    );
  }
}

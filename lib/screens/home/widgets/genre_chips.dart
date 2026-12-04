import 'package:material_ui/material_ui.dart';

import '../../../models/genre.dart';
import '../../../widgets/choice_pill.dart';

/// Row of genre pills: All, Action, Comedy...
/// selectedId == null means "All".
class GenreChips extends StatelessWidget {
  final int? selectedId;
  final ValueChanged<int?> onSelected;

  const GenreChips({
    super.key,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    // Row in a horizontal scroll view: the height follows the text size.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          ChoicePill(
            label: 'All',
            selected: selectedId == null,
            onTap: () => onSelected(null),
          ),
          for (final genre in mainGenres) ...[
            const SizedBox(width: 8),
            ChoicePill(
              label: genre.name,
              selected: selectedId == genre.id,
              onTap: () => onSelected(genre.id),
            ),
          ],
        ],
      ),
    );
  }
}

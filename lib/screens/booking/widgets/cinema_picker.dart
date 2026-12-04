import 'package:material_ui/material_ui.dart';

import '../../../models/cinema.dart';
import '../../../widgets/choice_pill.dart';

/// Pills to pick the cinema. Wrap = goes to a new line if there's no room.
class CinemaPicker extends StatelessWidget {
  final List<Cinema> cinemas;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const CinemaPicker({
    super.key,
    required this.cinemas,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (int i = 0; i < cinemas.length; i++)
          ChoicePill(
            // "Metro Cinema · 1.2 km" (no distance for the sample cinemas)
            label: cinemas[i].distanceText == null
                ? cinemas[i].name
                : '${cinemas[i].name} · ${cinemas[i].distanceText}',
            selected: i == selectedIndex,
            onTap: () => onSelected(i),
          ),
      ],
    );
  }
}

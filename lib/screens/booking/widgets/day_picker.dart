import 'package:material_ui/material_ui.dart';

import 'day_card.dart';

/// The next 5 days in one row. Each box gets the same width (Expanded),
/// so they always fit, on any phone.
class DayPicker extends StatelessWidget {
  final List<DateTime> days;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const DayPicker({
    super.key,
    required this.days,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < days.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: DayCard(
              day: days[i],
              selected: i == selectedIndex,
              onTap: () => onSelected(i),
            ),
          ),
        ],
      ],
    );
  }
}

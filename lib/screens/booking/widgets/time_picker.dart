import 'package:material_ui/material_ui.dart';

import '../../../models/showtime.dart';
import '../../../widgets/choice_pill.dart';

/// Pills for the show times. Times that already passed today are disabled.
class TimePicker extends StatelessWidget {
  final DateTime day;
  final int? selectedIndex; // null = nothing picked
  final ValueChanged<int> onSelected;

  const TimePicker({
    super.key,
    required this.day,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (int i = 0; i < showtimes.length; i++)
          ChoicePill(
            label: showtimes[i].label,
            selected: i == selectedIndex,
            // null onTap = disabled pill
            onTap: showtimes[i].isAvailableOn(day) ? () => onSelected(i) : null,
          ),
      ],
    );
  }
}

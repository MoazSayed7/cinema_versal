import 'package:material_ui/material_ui.dart';

import '../../../widgets/choice_pill.dart';

/// Two pills: "Upcoming" and "Past".
class TicketFilter extends StatelessWidget {
  final bool showPast;
  final ValueChanged<bool> onChanged;
  final int upcomingCount;
  final int pastCount;

  const TicketFilter({
    super.key,
    required this.showPast,
    required this.onChanged,
    required this.upcomingCount,
    required this.pastCount,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoicePill(
          label: 'Upcoming ($upcomingCount)',
          selected: !showPast,
          onTap: () => onChanged(false),
        ),
        ChoicePill(
          label: 'Past ($pastCount)',
          selected: showPast,
          onTap: () => onChanged(true),
        ),
      ],
    );
  }
}

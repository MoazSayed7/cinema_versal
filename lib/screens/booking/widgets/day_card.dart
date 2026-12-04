import 'package:material_ui/material_ui.dart';

import '../../../theme/app_colors.dart';
import '../../../utils/date_text.dart';

/// One day box: "Fri" on top, "4" below. Amber when selected.
class DayCard extends StatelessWidget {
  final DateTime day;
  final bool selected;
  final VoidCallback onTap;

  const DayCard({
    super.key,
    required this.day,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = selected ? AppColors.onAmber : AppColors.text;

    return Material(
      color: selected ? AppColors.amber : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: selected ? AppColors.amber : AppColors.line),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Text(
                DateText.weekday(day),
                style: TextStyle(fontSize: 12, color: textColor),
              ),
              const SizedBox(height: 2),
              Text(
                '${day.day}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

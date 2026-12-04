import 'package:material_ui/material_ui.dart';

import '../theme/app_text_styles.dart';

/// Small label + value on a ticket, e.g. "Time" / "6:30 PM".
class TicketInfoItem extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const TicketInfoItem({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.caption),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.body.copyWith(
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../theme/app_text_styles.dart';

/// A small colored square + its meaning, e.g. ■ Taken
class LegendItem extends StatelessWidget {
  final String label;
  final Color fill;
  final Color border;

  const LegendItem({
    super.key,
    required this.label,
    required this.fill,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: fill,
            border: Border.all(color: border, width: 1.5),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }
}

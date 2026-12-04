import 'package:material_ui/material_ui.dart';

import '../../../theme/app_colors.dart';
import 'legend_item.dart';

/// Explains the seat colors: Free, Yours, Taken.
class SeatLegend extends StatelessWidget {
  const SeatLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      alignment: WrapAlignment.center,
      spacing: 20,
      runSpacing: 8,
      children: [
        LegendItem(
          label: 'Free',
          fill: Colors.transparent,
          border: AppColors.line,
        ),
        LegendItem(
          label: 'Yours',
          fill: AppColors.amber,
          border: AppColors.amber,
        ),
        LegendItem(
          label: 'Taken',
          fill: AppColors.surface2,
          border: AppColors.surface2,
        ),
      ],
    );
  }
}

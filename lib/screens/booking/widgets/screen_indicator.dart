import 'package:material_ui/material_ui.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

/// The amber line that shows where the cinema screen is.
class ScreenIndicator extends StatelessWidget {
  const ScreenIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FractionallySizedBox(
          widthFactor: 0.75, // 75% of the seat map width
          child: Container(
            height: 6,
            decoration: BoxDecoration(
              color: AppColors.amber.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text('Screen', style: AppTextStyles.caption),
      ],
    );
  }
}

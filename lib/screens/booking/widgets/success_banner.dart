import 'package:material_ui/material_ui.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

/// Big teal check + "You're all set!" - the happy moment after booking.
class SuccessBanner extends StatelessWidget {
  const SuccessBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: AppColors.teal.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_rounded,
            size: 44,
            color: AppColors.teal,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          "You're all set!",
          textAlign: TextAlign.center,
          style: AppTextStyles.screenTitle,
        ),
        const SizedBox(height: 6),
        Text(
          'Your ticket is saved on this phone. Enjoy the movie!',
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(color: AppColors.textMuted),
        ),
      ],
    );
  }
}

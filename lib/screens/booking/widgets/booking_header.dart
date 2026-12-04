import 'package:material_ui/material_ui.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/round_icon_button.dart';

/// Back button + "Choose seats" + the movie title.
class BookingHeader extends StatelessWidget {
  final String movieTitle;

  const BookingHeader({super.key, required this.movieTitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        RoundIconButton(
          icon: Icons.arrow_back_rounded,
          tooltip: 'Back',
          backgroundColor: AppColors.surface,
          onTap: () => Navigator.pop(context),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Choose seats', style: AppTextStyles.sectionTitle),
              Text(
                movieTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

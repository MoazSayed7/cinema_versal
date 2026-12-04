import 'package:material_ui/material_ui.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

/// Small line under "CINEMA" that says where the cinemas come from.
class CinemaSourceNote extends StatelessWidget {
  final bool finding; // still looking with GPS
  final bool nearby; // true = real cinemas near the user

  const CinemaSourceNote({
    super.key,
    required this.finding,
    required this.nearby,
  });

  @override
  Widget build(BuildContext context) {
    IconData icon = Icons.info_outline_rounded;
    String text =
        'Sample cinemas · allow location in the Cinemas tab to see the ones near you';
    if (nearby) {
      icon = Icons.near_me_rounded;
      text = 'The nearest cinemas to you';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          if (finding)
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.teal,
              ),
            )
          else
            Icon(icon, size: 16, color: AppColors.teal),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              finding ? 'Finding cinemas near you...' : text,
              style: AppTextStyles.caption,
            ),
          ),
        ],
      ),
    );
  }
}

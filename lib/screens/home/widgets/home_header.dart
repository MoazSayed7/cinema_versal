import 'package:material_ui/material_ui.dart';

import '../../../theme/app_colors.dart';
import '../../../widgets/round_icon_button.dart';

/// Top row of Home: "Find cinemas near you" chip + search button.
class HomeHeader extends StatelessWidget {
  final VoidCallback onLocationTap;
  final VoidCallback onSearchTap;

  const HomeHeader({
    super.key,
    required this.onLocationTap,
    required this.onSearchTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      // chip on the left, search button on the right
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // teal = location, like in the design.
        // Flexible lets the button shrink on small phones (text gets "...").
        Flexible(
          child: TextButton.icon(
            onPressed: onLocationTap,
            icon: const Icon(Icons.location_on_outlined, size: 18),
            label: const Text(
              'Find cinemas near you',
              overflow: TextOverflow.ellipsis,
            ),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.teal,
              backgroundColor: AppColors.surface,
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        RoundIconButton(
          icon: Icons.search_rounded,
          tooltip: 'Search movies',
          onTap: onSearchTap,
          backgroundColor: AppColors.surface,
        ),
      ],
    );
  }
}

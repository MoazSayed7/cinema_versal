import 'package:material_ui/material_ui.dart';

import '../../../theme/app_colors.dart';

/// Cinema pin on the map with its number (same number as in the list).
class CinemaMarker extends StatelessWidget {
  final int number;
  final bool selected;
  final VoidCallback onTap;

  const CinemaMarker({
    super.key,
    required this.number,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? AppColors.amber : AppColors.surface,
          border: Border.all(color: AppColors.amber, width: 2),
        ),
        child: Text(
          '$number',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.onAmber : AppColors.amber,
          ),
        ),
      ),
    );
  }
}

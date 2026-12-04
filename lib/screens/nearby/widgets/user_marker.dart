import 'package:material_ui/material_ui.dart';

import '../../../theme/app_colors.dart';

/// "You are here": a teal dot with a soft ring.
class UserMarker extends StatelessWidget {
  const UserMarker({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.teal.withValues(alpha: 0.25),
      ),
      alignment: Alignment.center,
      child: Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.teal,
          border: Border.all(color: AppColors.background, width: 3),
        ),
      ),
    );
  }
}

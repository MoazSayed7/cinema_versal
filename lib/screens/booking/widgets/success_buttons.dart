import 'package:material_ui/material_ui.dart';

import '../../../theme/app_colors.dart';

/// "View my tickets" (main, amber) + "Back to home" (outlined).
class SuccessButtons extends StatelessWidget {
  final VoidCallback onViewTickets;
  final VoidCallback onBackHome;

  const SuccessButtons({
    super.key,
    required this.onViewTickets,
    required this.onBackHome,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: onViewTickets,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.amber,
            foregroundColor: AppColors.onAmber,
            minimumSize: const Size.fromHeight(52),
          ),
          child: const Text('View my tickets'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: onBackHome,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.text,
            side: const BorderSide(color: AppColors.line),
            minimumSize: const Size.fromHeight(52),
          ),
          child: const Text('Back to home'),
        ),
      ],
    );
  }
}

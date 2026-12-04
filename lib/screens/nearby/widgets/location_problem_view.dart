import 'package:material_ui/material_ui.dart';

import '../../../services/location_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

/// Shown when we can't get the location: says why + the right buttons.
class LocationProblemView extends StatelessWidget {
  final LocationProblem problem;
  final VoidCallback onRetry;
  final VoidCallback onOpenSettings;

  const LocationProblemView({
    super.key,
    required this.problem,
    required this.onRetry,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    // GPS off or blocked: only the phone settings can fix it
    final needsSettings =
        problem == LocationProblem.gpsOff ||
        problem == LocationProblem.deniedForever;

    String buttonText = 'Try again';
    if (needsSettings) buttonText = 'Open settings';
    if (problem == LocationProblem.denied) buttonText = 'Allow location';

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_off_outlined,
                size: 36,
                color: AppColors.teal,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              LocationException(problem).message,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: needsSettings ? onOpenSettings : onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.amber,
                foregroundColor: AppColors.onAmber,
                minimumSize: const Size(160, 48),
              ),
              child: Text(buttonText),
            ),
            // after changing the settings, come back and tap this
            if (needsSettings)
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.text,
                  minimumSize: const Size(160, 48),
                ),
                child: const Text('Try again'),
              ),
          ],
        ),
      ),
    );
  }
}

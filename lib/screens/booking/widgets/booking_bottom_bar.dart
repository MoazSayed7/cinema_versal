import 'package:material_ui/material_ui.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/max_width_box.dart';

/// Bottom bar: "2 seats · D4, D5" + the Confirm button.
/// The button is disabled until at least one seat is picked.
class BookingBottomBar extends StatelessWidget {
  final List<String> seats;
  final bool isSaving;
  final VoidCallback? onConfirm;

  const BookingBottomBar({
    super.key,
    required this.seats,
    required this.isSaving,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final count = seats.length;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bottomBar,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: MaxWidthBox(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        count == 1 ? '1 seat' : '$count seats',
                        style: AppTextStyles.caption,
                      ),
                      Text(
                        count == 0 ? 'Pick your seats' : seats.join(', '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.sectionTitle,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: isSaving ? null : onConfirm,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.amber,
                    foregroundColor: AppColors.onAmber,
                    disabledBackgroundColor: AppColors.surface2,
                    disabledForegroundColor: AppColors.textFaint,
                    minimumSize: const Size(0, 52),
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                  ),
                  child: Text(isSaving ? 'Saving...' : 'Confirm'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

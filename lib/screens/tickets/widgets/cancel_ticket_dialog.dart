import 'package:material_ui/material_ui.dart';

import '../../../models/booking.dart';
import '../../../theme/app_colors.dart';

/// Asks "Cancel this ticket?" before deleting it.
/// Returns true if the user pressed "Yes, cancel".
Future<bool> showCancelTicketDialog(
  BuildContext context,
  Booking booking,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.surface,
      title: const Text('Cancel this ticket?'),
      content: Text(
        '${booking.movieTitle}\n'
        '${booking.dateText} · ${booking.time} · ${booking.seatsText}\n\n'
        'This cannot be undone.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          style: TextButton.styleFrom(foregroundColor: AppColors.text),
          child: const Text('Keep it'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: AppColors.coral),
          child: const Text('Yes, cancel'),
        ),
      ],
    ),
  );
  return result ?? false; // tapped outside = keep it
}

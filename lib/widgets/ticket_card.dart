import 'package:material_ui/material_ui.dart';

import '../models/booking.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'movie_image.dart';
import 'ticket_info_item.dart';
import 'ticket_tear_line.dart';

/// A booked ticket: movie, cinema, date, time, seats and booking code.
/// Used on the success screen and in the Tickets tab.
class TicketCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback? onCancel; // null = no cancel button

  const TicketCard({super.key, required this.booking, this.onCancel});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // movie + cinema
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                MovieImage(
                  url: booking.posterUrl,
                  width: 56,
                  height: 84,
                  radius: 10,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.movieTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.sectionTitle,
                      ),
                      const SizedBox(height: 4),
                      Text(booking.cinemaName, style: AppTextStyles.caption),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // date / time / seats - Wrap moves items down if there's no room
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Wrap(
              spacing: 28,
              runSpacing: 12,
              children: [
                TicketInfoItem(label: 'Date', value: booking.dateText),
                TicketInfoItem(label: 'Time', value: booking.time),
                TicketInfoItem(
                  label: 'Seats',
                  value: booking.seatsText,
                  valueColor: AppColors.amber,
                ),
              ],
            ),
          ),

          const TicketTearLine(),

          // booking code + cancel
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
            child: Row(
              children: [
                const Icon(Icons.qr_code_2_rounded, color: AppColors.textMuted),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Show at the door', style: AppTextStyles.caption),
                      Text(
                        booking.code,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onCancel != null)
                  TextButton(
                    onPressed: onCancel,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.coral,
                      minimumSize: const Size(44, 44),
                    ),
                    child: const Text('Cancel'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

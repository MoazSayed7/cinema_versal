import 'package:material_ui/material_ui.dart';

import '../../models/booking.dart';
import '../../services/db_helper.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_tabs.dart';
import '../../widgets/max_width_box.dart';
import '../../widgets/message_view.dart';
import '../../widgets/screen_title.dart';
import '../../widgets/ticket_card.dart';
import 'widgets/cancel_ticket_dialog.dart';
import 'widgets/ticket_filter.dart';

/// Tickets tab: the bookings saved in SQLite, upcoming or past.
class TicketsScreen extends StatefulWidget {
  const TicketsScreen({super.key});

  @override
  State<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> {
  late Future<List<Booking>> _bookings;
  bool _showPast = false;

  @override
  void initState() {
    super.initState();
    _bookings = DbHelper.getBookings();
    // reload when a ticket is booked or cancelled anywhere in the app
    DbHelper.changes.addListener(_reload);
  }

  @override
  void dispose() {
    DbHelper.changes.removeListener(_reload);
    super.dispose();
  }

  void _reload() {
    setState(() {
      _bookings = DbHelper.getBookings();
    });
  }

  Future<void> _cancel(Booking booking) async {
    final yes = await showCancelTicketDialog(context, booking);
    if (!yes) return;
    await DbHelper.deleteBooking(booking.id!); // the listener reloads the list
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Ticket cancelled')));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: MaxWidthBox(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          children: [
            // the title is always there, even while loading
            const ScreenTitle(title: 'My tickets'),
            const SizedBox(height: 20),
            FutureBuilder<List<Booking>>(
              future: _bookings,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: CircularProgressIndicator(color: AppColors.amber),
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return const MessageView(
                    icon: Icons.error_outline_rounded,
                    text: "Couldn't open your tickets.",
                  );
                }
                return _buildTickets(snapshot.data!);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTickets(List<Booking> all) {
    final upcoming = all.where((b) => !b.isPast).toList();
    // past tickets: the newest first
    final past = all.where((b) => b.isPast).toList().reversed.toList();
    final shown = _showPast ? past : upcoming;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TicketFilter(
          showPast: _showPast,
          upcomingCount: upcoming.length,
          pastCount: past.length,
          onChanged: (value) => setState(() => _showPast = value),
        ),
        const SizedBox(height: 20),
        if (shown.isEmpty)
          MessageView(
            icon: Icons.confirmation_number_outlined,
            text: _showPast
                ? 'No past tickets yet.'
                : 'No tickets yet.\nPick a movie and book your seats.',
            buttonText: _showPast ? null : 'Find a movie',
            onButtonTap: () => AppTabs.open(AppTabs.home),
          )
        else
          for (final booking in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: TicketCard(
                booking: booking,
                // you can only cancel tickets for future shows
                onCancel: booking.isPast ? null : () => _cancel(booking),
              ),
            ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../models/booking.dart';
import '../../utils/app_tabs.dart';
import '../../widgets/max_width_box.dart';
import '../../widgets/ticket_card.dart';
import 'widgets/success_banner.dart';
import 'widgets/success_buttons.dart';

/// Shown after the booking is saved: "You're all set!" + the ticket.
class BookingSuccessScreen extends StatelessWidget {
  final Booking booking;

  const BookingSuccessScreen({super.key, required this.booking});

  /// Closes all pushed screens (details, booking...) and opens a tab.
  void _goToTab(BuildContext context, int tab) {
    Navigator.popUntil(context, (route) => route.isFirst);
    AppTabs.open(tab);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: MaxWidthBox(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 16),
              const SuccessBanner(),
              const SizedBox(height: 28),
              TicketCard(booking: booking),
              const SizedBox(height: 28),
              SuccessButtons(
                onViewTickets: () => _goToTab(context, AppTabs.tickets),
                onBackHome: () => _goToTab(context, AppTabs.home),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

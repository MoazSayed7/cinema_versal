import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:cinema_versal/main.dart';

void main() {
  // Don't download fonts during tests
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('Bottom bar switches between tabs', (WidgetTester tester) async {
    await tester.pumpWidget(const CinemaVersalApp());

    // Home tab is shown first
    expect(find.text("What's on tonight?"), findsOneWidget);

    // Tap "Tickets" in the bottom bar
    await tester.tap(find.text('Tickets'));
    await tester.pump();

    expect(find.text('My tickets'), findsOneWidget);
  });
}

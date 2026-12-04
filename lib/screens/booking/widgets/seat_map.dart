import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../models/seat_plan.dart';
import '../../../theme/app_text_styles.dart';
import 'seat_button.dart';

/// All the seats: 6 rows (A-F) x 8 seats, with an aisle in the middle.
/// The seat size is calculated from the screen width, so it always fits.
class SeatMap extends StatelessWidget {
  final Set<String> takenSeats;
  final Set<String> selectedSeats;
  final ValueChanged<String> onSeatTap;

  const SeatMap({
    super.key,
    required this.takenSeats,
    required this.selectedSeats,
    required this.onSeatTap,
  });

  static const double _gap = 6;
  static const double _aisle = 16;
  static const double _rowLabelWidth = 20;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // free width for the seats = total - row letter - gaps - aisle
        const seats = SeatPlan.seatsPerRow;
        final freeWidth =
            constraints.maxWidth - _rowLabelWidth - _gap * (seats - 1) - _aisle;
        // not bigger than 40 on tablets
        // (floor = round down, so tiny decimals never overflow)
        final seatSize = min(40.0, (freeWidth / seats).floorToDouble());

        return Column(
          children: [
            for (final row in SeatPlan.rows)
              Padding(
                padding: const EdgeInsets.only(bottom: _gap),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: _rowLabelWidth,
                      child: Text(row, style: AppTextStyles.caption),
                    ),
                    for (int n = 1; n <= seats; n++) ...[
                      if (n > 1) SizedBox(width: n == 5 ? _aisle + _gap : _gap),
                      SeatButton(
                        seatId: '$row$n',
                        size: seatSize,
                        state: _stateOf('$row$n'),
                        onTap: () => onSeatTap('$row$n'),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  SeatState _stateOf(String seat) {
    if (takenSeats.contains(seat)) return SeatState.taken;
    if (selectedSeats.contains(seat)) return SeatState.selected;
    return SeatState.free;
  }
}

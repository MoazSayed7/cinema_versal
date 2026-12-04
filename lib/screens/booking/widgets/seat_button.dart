import 'package:material_ui/material_ui.dart';

import '../../../theme/app_colors.dart';

/// The 3 looks a seat can have.
enum SeatState { free, selected, taken }

/// One seat in the hall.
class SeatButton extends StatelessWidget {
  final String seatId; // "D4"
  final SeatState state;
  final double size;
  final VoidCallback onTap;

  const SeatButton({
    super.key,
    required this.seatId,
    required this.state,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color fill = Colors.transparent;
    Color border = AppColors.line;
    if (state == SeatState.selected) {
      fill = AppColors.amber;
      border = AppColors.amber;
    } else if (state == SeatState.taken) {
      fill = AppColors.surface2;
      border = AppColors.surface2;
    }

    // Semantics: screen readers say "Seat D4, taken"
    return Semantics(
      button: true,
      label: 'Seat $seatId, ${state.name}',
      child: GestureDetector(
        onTap: state == SeatState.taken ? null : onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: fill,
            border: Border.all(color: border, width: 1.5),
            // a bit rounder on top, like a seat back
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(size * 0.3),
              bottom: Radius.circular(size * 0.2),
            ),
          ),
        ),
      ),
    );
  }
}

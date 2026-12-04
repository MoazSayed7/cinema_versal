import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// The "tear here" line of a paper ticket:
/// two half-circles cut on the sides and a dashed line between them.
class TicketTearLine extends StatelessWidget {
  const TicketTearLine({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      child: Row(
        children: [
          _halfCircle(isLeft: true),
          // dashed line: as many dashes as fit in the width
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final count = (constraints.maxWidth / 10).floor();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (int i = 0; i < count; i++)
                      Container(width: 5, height: 2, color: AppColors.line),
                  ],
                );
              },
            ),
          ),
          _halfCircle(isLeft: false),
        ],
      ),
    );
  }

  /// Half circle in the page color, so it looks "cut out" of the ticket.
  Widget _halfCircle({required bool isLeft}) {
    return Container(
      width: 10,
      height: 20,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: isLeft
            ? const BorderRadius.horizontal(right: Radius.circular(10))
            : const BorderRadius.horizontal(left: Radius.circular(10)),
      ),
    );
  }
}

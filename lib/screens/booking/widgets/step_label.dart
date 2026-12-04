import 'package:material_ui/material_ui.dart';

import '../../../theme/app_text_styles.dart';

/// Small grey title above each booking step: CINEMA, DAY, TIME, SEATS.
class StepLabel extends StatelessWidget {
  final String text;

  const StepLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.caption.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

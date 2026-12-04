import 'package:material_ui/material_ui.dart';

import '../theme/app_text_styles.dart';

/// Big title at the top of a tab screen, with an optional small line above it.
/// Example: "Good evening" + "What's on tonight?"
class ScreenTitle extends StatelessWidget {
  final String title;
  final String? subtitle;

  const ScreenTitle({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (subtitle != null) ...[
          Text(subtitle!, style: AppTextStyles.caption.copyWith(fontSize: 15)),
          const SizedBox(height: 6),
        ],
        Text(title, style: AppTextStyles.screenTitle),
      ],
    );
  }
}

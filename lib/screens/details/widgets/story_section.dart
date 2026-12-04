import 'package:material_ui/material_ui.dart';

import '../../../theme/app_text_styles.dart';

/// "Story" title + the movie overview text.
class StorySection extends StatelessWidget {
  final String overview;

  const StorySection({super.key, required this.overview});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Story', style: AppTextStyles.sectionTitle),
        const SizedBox(height: 8),
        Text(
          overview.isEmpty ? 'No story available yet.' : overview,
          style: AppTextStyles.body.copyWith(color: const Color(0xFFC5CAD3)),
        ),
      ],
    );
  }
}

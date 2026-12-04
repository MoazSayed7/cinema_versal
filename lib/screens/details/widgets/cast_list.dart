import 'package:material_ui/material_ui.dart';

import '../../../models/cast_member.dart';
import '../../../theme/app_text_styles.dart';
import 'cast_avatar.dart';

/// "Cast" title + a side-scrolling row of actors.
class CastList extends StatelessWidget {
  final List<CastMember> cast;

  const CastList({super.key, required this.cast});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text('Cast', style: AppTextStyles.sectionTitle),
        ),
        const SizedBox(height: 12),
        // Row in a horizontal scroll view: the height follows the content,
        // so long names or bigger text never overflow.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final member in cast)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: CastAvatar(member: member),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

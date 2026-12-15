import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/apksim_cache.dart';
import '../../../models/cast_member.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

/// Round actor photo (or initials) with the name under it.
class CastAvatar extends StatelessWidget {
  final CastMember member;

  const CastAvatar({super.key, required this.member});

  @override
  Widget build(BuildContext context) {
    final photo = member.photoUrl;

    return SizedBox(
      width: 72,
      child: Column(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.surface2,
            // cached, like the posters
            foregroundImage: photo == null
                ? null
                : CachedNetworkImageProvider(
                    photo,
                    cacheManager: apksimCacheManager,
                  ),
            child: Text(
              member.initials,
              style: const TextStyle(
                color: AppColors.text,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            member.name,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}

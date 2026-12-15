import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../core/apksim_cache.dart';
import '../theme/app_colors.dart';

/// Shows a picture from the internet (poster, backdrop, actor photo).
/// While it loads, or if there is no picture, it shows a calm grey box.
class MovieImage extends StatelessWidget {
  final String? url;
  final double? width;
  final double? height;
  final double radius;
  final IconData fallbackIcon;

  const MovieImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.radius = 0,
    this.fallbackIcon = Icons.movie_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(kApksim ? 0 : radius),
      child: SizedBox(
        width: width,
        height: height,
        child: url == null
            ? _placeholder()
            // CachedNetworkImage saves the picture on the phone,
            // so next time it shows instantly (and works offline).
            : CachedNetworkImage(
                imageUrl: url!,
                cacheManager: apksimCacheManager, // null on real devices = default behaviour
                fit: BoxFit.cover,
                // grey box while loading
                placeholder: (context, url) =>
                    Container(color: AppColors.surface2),
                // icon if the picture fails
                errorWidget: (context, url, error) {
                  debugPrint('IMG FAIL $url -> $error');
                  return _placeholder();
                },
                errorListener: (e) => debugPrint('IMG ERR $e'),
              ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: AppColors.surface2,
      child: Icon(fallbackIcon, color: AppColors.textFaint),
    );
  }
}

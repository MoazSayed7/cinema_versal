import 'package:material_ui/material_ui.dart';

import '../../../models/cinema.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

/// One cinema in the list: number, name, address, distance, directions.
class CinemaTile extends StatelessWidget {
  final Cinema cinema;
  final int number;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onDirections;

  const CinemaTile({
    super.key,
    required this.cinema,
    required this.number,
    required this.selected,
    required this.onTap,
    required this.onDirections,
  });

  @override
  Widget build(BuildContext context) {
    // the line under the name: "1.2 km · Talaat Harb Street"
    final details = [
      cinema.distanceText,
      cinema.address,
    ].whereType<String>().join(' · ');

    return Material(
      color: selected ? AppColors.surface2 : AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.amber : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.background,
                child: Text(
                  '$number',
                  style: const TextStyle(
                    color: AppColors.amber,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cinema.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (details.isNotEmpty)
                      Text(
                        details,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onDirections,
                tooltip: 'Directions',
                icon: const Icon(Icons.directions_rounded),
                color: AppColors.teal,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

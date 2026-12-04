import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// A pill you can pick: genres, cinemas, show times...
/// Amber when selected, outlined when not.
/// If onTap is null the pill is disabled (grey), e.g. a show time that passed.
class ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;

    Color textColor = AppColors.text;
    if (selected) textColor = AppColors.onAmber;
    if (disabled) textColor = AppColors.textFaint;

    return Material(
      color: selected ? AppColors.amber : Colors.transparent,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? AppColors.amber : AppColors.line),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Container(
          // at least 40 tall, grows if the text is bigger
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: textColor,
              decoration: disabled ? TextDecoration.lineThrough : null,
            ),
          ),
        ),
      ),
    );
  }
}

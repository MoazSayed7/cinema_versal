import 'package:material_ui/material_ui.dart';

/// Round 44px button with one icon (back, favorite, search...).
class RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip; // read by screen readers
  final Color iconColor;
  final Color backgroundColor;

  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.iconColor = const Color(0xFFECEEF2),
    this.backgroundColor = const Color(0x990E1117),
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      icon: Icon(icon, size: 22),
      color: iconColor,
      style: IconButton.styleFrom(
        backgroundColor: backgroundColor,
        fixedSize: const Size(44, 44),
      ),
    );
  }
}

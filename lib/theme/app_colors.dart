import 'package:material_ui/material_ui.dart';

/// All the colors of the app, taken from the design's style guide.
/// Use these instead of writing hex codes inside the screens.
class AppColors {
  // Backgrounds (soft navy, not pure black - easier on the eyes)
  static const Color background = Color(0xFF0E1117);
  static const Color surface = Color(0xFF171B23); // cards
  static const Color surface2 = Color(0xFF20252F); // raised items
  static const Color bottomBar = Color(0xFF141820);
  static const Color line = Color(0xFF2A303B); // borders

  // Text (off-white, not pure white)
  static const Color text = Color(0xFFECEEF2);
  static const Color textMuted = Color(0xFFA3AAB7);
  static const Color textFaint = Color(0xFF8A92A1);

  // Accents
  static const Color amber = Color(0xFFF4B54A); // main actions only
  static const Color onAmber = Color(0xFF1B1408); // text on amber buttons
  static const Color teal = Color(0xFF7FD3C7); // location / GPS
  static const Color coral = Color(0xFFF08A6C); // favorites
}

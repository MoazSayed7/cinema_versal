import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// The 4 text sizes of the app (from the style guide).
/// Titles use Space Grotesk, everything else uses Inter.
class AppTextStyles {
  // 28 - screen title, e.g. "What's on tonight?"
  static TextStyle screenTitle = GoogleFonts.spaceGrotesk(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
    height: 1.2,
  );

  // 18 - section title, e.g. "Now playing"
  static TextStyle sectionTitle = GoogleFonts.spaceGrotesk(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
  );

  // 15 - normal text and buttons
  static TextStyle body = GoogleFonts.inter(
    fontSize: 15,
    color: AppColors.text,
    height: 1.5,
  );

  // 12 - small labels and captions
  static TextStyle caption = GoogleFonts.inter(
    fontSize: 12,
    color: AppColors.textMuted,
  );
}

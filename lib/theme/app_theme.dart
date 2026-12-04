import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

/// The dark theme used by the whole app.
class AppTheme {
  static ThemeData dark() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.amber,
        onPrimary: AppColors.onAmber,
        secondary: AppColors.teal,
        surface: AppColors.surface,
        onSurface: AppColors.text,
        error: AppColors.coral,
      ),
      // Inter is the default font for all text
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme)
          .copyWith(
            headlineSmall: AppTextStyles.screenTitle,
            titleMedium: AppTextStyles.sectionTitle,
            bodyMedium: AppTextStyles.body,
            bodySmall: AppTextStyles.caption,
          ),
      dividerColor: AppColors.line,
      // dark, floating snackbars (the default one is bright white)
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surface2,
        contentTextStyle: AppTextStyles.body.copyWith(color: AppColors.text),
        actionTextColor: AppColors.amber,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

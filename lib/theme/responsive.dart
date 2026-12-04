import 'package:material_ui/material_ui.dart';

/// Small helpers so the UI fits every screen size.
///   phone:  less than 600 wide
///   tablet: 600 or wider (or a phone turned sideways)
class Responsive {
  static double width(BuildContext context) => MediaQuery.sizeOf(context).width;

  static double height(BuildContext context) =>
      MediaQuery.sizeOf(context).height;

  static bool isTablet(BuildContext context) => width(context) >= 600;

  /// Biggest text size the app allows.
  /// Users with big system text still get bigger text, just not so big
  /// that the layout breaks.
  static const double maxTextScale = 1.3;

  /// Widest a column of text should be (long lines are hard to read).
  static const double maxContentWidth = 700;
}

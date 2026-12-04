import 'package:material_ui/material_ui.dart';

/// The 5 bottom-bar tabs, and a way to open one from any screen.
/// Example: AppTabs.open(AppTabs.tickets);
class AppTabs {
  static const int home = 0;
  static const int search = 1;
  static const int cinemas = 2;
  static const int saved = 3;
  static const int tickets = 4;

  /// The tab that is open now. MainShell listens to it.
  static final ValueNotifier<int> current = ValueNotifier(home);

  static void open(int tab) {
    current.value = tab;
  }
}

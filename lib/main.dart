import 'package:material_ui/material_ui.dart';

import 'screens/main_shell.dart';
import 'theme/app_theme.dart';
import 'theme/responsive.dart';

void main() {
  runApp(const CinemaVersalApp());
}

class CinemaVersalApp extends StatelessWidget {
  const CinemaVersalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cinema Versal',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      // Respect the phone's text size setting, but not above 1.3x,
      // so the layout never breaks on any screen.
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: Responsive.maxTextScale,
        child: child!,
      ),
      home: const MainShell(),
    );
  }
}

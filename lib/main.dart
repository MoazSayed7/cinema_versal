import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:ok_http/ok_http.dart';

import 'screens/main_shell.dart';
import 'theme/app_theme.dart';
import 'theme/responsive.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (const bool.fromEnvironment('APKSIM')) {
    final client = OkHttpClient();

    // direct test: does the network work through OkHttp?
    try {
      final r = await client.get(
        Uri.https('pub.dev', '/api/packages/ok_http/score'),
      );
      debugPrint('APKSIM ok_http test: status ${r.statusCode}');
    } catch (e) {
      debugPrint('APKSIM ok_http test FAILED: $e');
    }

    // any code in the app using package:http goes through OkHttp
    http.runWithClient(() => runApp(const CinemaVersalApp()), () => client);
    return;
  }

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
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: Responsive.maxTextScale,
        child: child!,
      ),
      home: const MainShell(),
    );
  }
}

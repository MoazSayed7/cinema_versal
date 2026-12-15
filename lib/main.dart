import 'package:cached_network_image/cached_network_image.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:ok_http/ok_http.dart';

import 'screens/main_shell.dart';
import 'theme/app_theme.dart';
import 'theme/responsive.dart';

void main() {
  if (const bool.fromEnvironment('APKSIM')) {
    http.runWithClient(() async {
      WidgetsFlutterBinding.ensureInitialized();
      CachedNetworkImage.logLevel = CacheManagerLogLevel.verbose;
      final test =
          http.Client(); // this is OkHttp because we're inside the zone
      try {
        final r = await test.get(
          Uri.https('pub.dev', '/api/packages/ok_http/score'),
        );
        debugPrint('APKSIM ok_http test: status ${r.statusCode}');
      } catch (e) {
        debugPrint('APKSIM ok_http test FAILED: $e');
      }

      runApp(const CinemaVersalApp());
    }, () => OkHttpClient());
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

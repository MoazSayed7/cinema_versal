import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/main_shell.dart';
import 'theme/app_theme.dart';
import 'theme/responsive.dart';

// Debug only: gives Dart the root certificates itself,
// because apksim doesn't provide them where Dart looks.
class _ApksimHttpOverrides extends HttpOverrides {
  _ApksimHttpOverrides(this.ctx);
  final SecurityContext ctx;

  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(ctx);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kDebugMode) {
    final pem = await rootBundle.load('assets/certs/cacert.pem');
    final ctx = SecurityContext(withTrustedRoots: false)
      ..setTrustedCertificatesBytes(pem.buffer.asUint8List());
    HttpOverrides.global = _ApksimHttpOverrides(ctx);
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
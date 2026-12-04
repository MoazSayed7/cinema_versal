import 'package:material_ui/material_ui.dart';

import '../theme/app_text_styles.dart';

/// TMDB asks every app that uses their API to show this credit.
class TmdbCredit extends StatelessWidget {
  const TmdbCredit({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          'Movie data and images from TMDB.\n'
          'This app uses the TMDB API but is not endorsed or certified by TMDB.',
          textAlign: TextAlign.center,
          style: AppTextStyles.caption,
        ),
      ),
    );
  }
}

// Responsive tests: draw every screen on many phone/tablet sizes,
// with normal and big text. If anything overflows (the yellow/black
// stripes), Flutter reports an error and the test fails.
//
// Run with: flutter test

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:cinema_versal/main.dart';
import 'package:cinema_versal/models/booking.dart';
import 'package:cinema_versal/models/cast_member.dart';
import 'package:cinema_versal/models/cinema.dart';
import 'package:cinema_versal/models/movie.dart';
import 'package:cinema_versal/models/showtime.dart';
import 'package:cinema_versal/screens/booking/booking_screen.dart';
import 'package:cinema_versal/screens/booking/booking_success_screen.dart';
import 'package:cinema_versal/screens/booking/widgets/booking_bottom_bar.dart';
import 'package:cinema_versal/screens/booking/widgets/booking_header.dart';
import 'package:cinema_versal/screens/booking/widgets/cinema_picker.dart';
import 'package:cinema_versal/screens/booking/widgets/cinema_source_note.dart';
import 'package:cinema_versal/screens/booking/widgets/day_picker.dart';
import 'package:cinema_versal/screens/booking/widgets/screen_indicator.dart';
import 'package:cinema_versal/screens/booking/widgets/seat_legend.dart';
import 'package:cinema_versal/screens/booking/widgets/seat_map.dart';
import 'package:cinema_versal/screens/booking/widgets/time_picker.dart';
import 'package:cinema_versal/screens/details/details_screen.dart';
import 'package:cinema_versal/screens/details/widgets/book_bar.dart';
import 'package:cinema_versal/screens/details/widgets/cast_list.dart';
import 'package:cinema_versal/screens/details/widgets/details_backdrop.dart';
import 'package:cinema_versal/screens/details/widgets/details_info.dart';
import 'package:cinema_versal/screens/details/widgets/genre_tags.dart';
import 'package:cinema_versal/screens/details/widgets/story_section.dart';
import 'package:cinema_versal/screens/favorites/favorites_screen.dart';
import 'package:cinema_versal/screens/favorites/widgets/favorites_grid.dart';
import 'package:cinema_versal/screens/home/widgets/coming_soon_row.dart';
import 'package:cinema_versal/screens/home/widgets/genre_chips.dart';
import 'package:cinema_versal/screens/home/widgets/home_header.dart';
import 'package:cinema_versal/screens/home/widgets/now_playing_slider.dart';
import 'package:cinema_versal/screens/search/widgets/genre_grid.dart';
import 'package:cinema_versal/screens/nearby/widgets/cinema_list.dart';
import 'package:cinema_versal/screens/nearby/widgets/cinemas_map.dart';
import 'package:cinema_versal/screens/nearby/widgets/location_problem_view.dart';
import 'package:cinema_versal/screens/search/widgets/search_results.dart';
import 'package:cinema_versal/screens/tickets/tickets_screen.dart';
import 'package:cinema_versal/services/db_helper.dart';
import 'package:cinema_versal/services/location_service.dart';
import 'package:cinema_versal/theme/app_theme.dart';
import 'package:cinema_versal/widgets/screen_title.dart';
import 'package:cinema_versal/widgets/ticket_card.dart';

// ---------- Screen sizes to test (width x height) ----------
const sizes = {
  'small phone 320x568': Size(320, 568),
  'android 360x640': Size(360, 640),
  'iPhone 390x844': Size(390, 844),
  'big phone 430x932': Size(430, 932),
  'small phone sideways 568x320': Size(568, 320),
  'phone sideways 844x390': Size(844, 390),
  'tablet 768x1024': Size(768, 1024),
  'tablet sideways 1280x800': Size(1280, 800),
};

// Normal text and the biggest text the app allows (see Responsive)
const textScales = [1.0, 1.3];

// ---------- Fake data (long titles on purpose) ----------
Movie fakeMovie(int i) => Movie(
  id: i,
  title: 'A Really Long Movie Title That Keeps Going Part $i',
  overview: 'A long story text to see how the screen handles many lines. ' * 6,
  posterPath: null, // no network images in tests
  backdropPath: null,
  rating: 7.8,
  releaseDate: '2026-12-25',
  genreIds: [28, 18],
);

final fakeMovies = List.generate(8, fakeMovie);

final fakeCast = List.generate(
  8,
  (i) => CastMember(
    name: 'Actor With A Very Long Name $i',
    character: 'Someone',
    profilePath: null,
  ),
);

Booking fakeBooking(String date, {int? id}) => Booking(
  id: id,
  movieId: 1,
  movieTitle: 'A Really Long Movie Title That Keeps Going Forever',
  posterPath: null,
  cinemaName: 'A Cinema With A Very Very Long Name Downtown',
  date: date,
  time: '9:45 PM',
  seats: ['A1', 'A2', 'B7', 'B8', 'C3', 'F8'],
);

final fakeCinemas = List.generate(
  8,
  (i) => Cinema(
    name: 'A Cinema With A Really Long Name In The Mall $i',
    lat: 30.04 + i * 0.01,
    lon: 31.23 + i * 0.01,
    address: 'Some Very Long Street Name, A Long Neighbourhood Name',
    distanceKm: 0.4 + i * 1.7,
  ),
);

// ---------- Helpers ----------

/// A fake API call that fails a moment later, like having no internet.
Future<List<Movie>> failingRequest() async {
  await Future<void>.delayed(const Duration(milliseconds: 10));
  throw Exception('no internet');
}

/// Sets the test screen size and text size.
void setScreen(WidgetTester tester, Size size, double textScale) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Shows one widget inside our theme, like a real screen.
Widget wrap(Widget body, {Widget? bottom}) {
  return MaterialApp(
    theme: AppTheme.dark(),
    home: Scaffold(body: body, bottomNavigationBar: bottom),
  );
}

/// Lets futures finish and draws a few frames
/// (we don't use pumpAndSettle because loading spinners never "settle").
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  // Don't download fonts during tests
  GoogleFonts.config.allowRuntimeFetching = false;

  // A real SQLite database, kept in memory, for the Saved/Tickets tabs
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    DbHelper.testPath = inMemoryDatabasePath;
    for (int i = 0; i < 5; i++) {
      await DbHelper.addFavorite(fakeMovie(i));
    }
    await DbHelper.addBooking(fakeBooking('2099-01-01'));
    await DbHelper.addBooking(fakeBooking('2099-02-01'));
    await DbHelper.addBooking(fakeBooking('2000-01-01'));
  });
  tearDownAll(DbHelper.close);

  for (final entry in sizes.entries) {
    for (final scale in textScales) {
      final name = '${entry.key}, text x$scale';
      final size = entry.value;

      testWidgets('All tabs fit - $name', (tester) async {
        setScreen(tester, size, scale);
        await tester.pumpWidget(const CinemaVersalApp());
        await settle(tester);

        for (final tab in ['Search', 'Cinemas', 'Saved', 'Tickets', 'Home']) {
          await tester.tap(find.text(tab).last);
          await settle(tester);
        }
      });

      testWidgets('Home with movies fits - $name', (tester) async {
        setScreen(tester, size, scale);
        await tester.pumpWidget(
          wrap(
            ListView(
              children: [
                HomeHeader(onLocationTap: () {}, onSearchTap: () {}),
                const ScreenTitle(
                  title: "What's on tonight?",
                  subtitle: 'Good evening',
                ),
                GenreChips(selectedId: null, onSelected: (_) {}),
                NowPlayingSlider(
                  future: Future.value(fakeMovies),
                  genreId: null,
                  onMovieTap: (_) {},
                  onRetry: () {},
                ),
                ComingSoonRow(
                  future: Future.value(fakeMovies),
                  genreId: null,
                  onMovieTap: (_) {},
                ),
              ],
            ),
          ),
        );
        await settle(tester);
      });

      testWidgets('Home error state fits - $name', (tester) async {
        setScreen(tester, size, scale);
        await tester.pumpWidget(
          wrap(
            ListView(
              children: [
                NowPlayingSlider(
                  future: failingRequest(),
                  genreId: null,
                  onMovieTap: (_) {},
                  onRetry: () {},
                ),
                ComingSoonRow(
                  future: failingRequest(),
                  genreId: null,
                  onMovieTap: (_) {},
                ),
              ],
            ),
          ),
        );
        await settle(tester);
      });

      testWidgets('Details with all data fits - $name', (tester) async {
        setScreen(tester, size, scale);
        final movie = fakeMovie(1);
        await tester.pumpWidget(
          wrap(
            ListView(
              children: [
                DetailsBackdrop(
                  movie: movie,
                  isSaved: true,
                  onBack: () {},
                  onToggleSave: () {},
                  onPlayTrailer: () {},
                ),
                DetailsInfo(movie: movie, runtimeText: '2h 39m'),
                const GenreTags(
                  genres: ['Science Fiction', 'Adventure', 'Drama', 'Family'],
                ),
                StorySection(overview: movie.overview),
                CastList(cast: fakeCast),
              ],
            ),
            bottom: BookBar(onBook: () {}, label: 'Pre-book · opens Dec 25'),
          ),
        );
        await settle(tester);
      });

      testWidgets('Details screen (loading/offline) fits - $name', (
        tester,
      ) async {
        setScreen(tester, size, scale);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            home: DetailsScreen(movie: fakeMovie(2)),
          ),
        );
        await settle(tester);
      });

      testWidgets('Search results and genres fit - $name', (tester) async {
        setScreen(tester, size, scale);
        await tester.pumpWidget(
          wrap(
            ListView(
              padding: const EdgeInsets.all(24),
              children: [
                GenreGrid(onGenreTap: (_) {}),
                SearchResults(
                  title: 'Results for "a very long search text here"',
                  future: Future.value(fakeMovies),
                  onMovieTap: (_) {},
                ),
                SearchResults(
                  title: 'Empty',
                  future: Future.value(<Movie>[]),
                  onMovieTap: (_) {},
                ),
              ],
            ),
          ),
        );
        await settle(tester);
      });

      testWidgets('Booking pickers and seats fit - $name', (tester) async {
        setScreen(tester, size, scale);
        final days = bookingDays();
        await tester.pumpWidget(
          wrap(
            ListView(
              padding: const EdgeInsets.all(24),
              children: [
                BookingHeader(movieTitle: fakeMovie(1).title),
                CinemaPicker(
                  cinemas: sampleCinemas,
                  selectedIndex: 1,
                  onSelected: (_) {},
                ),
                DayPicker(days: days, selectedIndex: 0, onSelected: (_) {}),
                TimePicker(day: days[1], selectedIndex: 1, onSelected: (_) {}),
                const ScreenIndicator(),
                SeatMap(
                  takenSeats: const {'A1', 'C4', 'C5', 'F8'},
                  selectedSeats: const {'D4', 'D5'},
                  onSeatTap: (_) {},
                ),
                const SeatLegend(),
              ],
            ),
            bottom: BookingBottomBar(
              seats: const ['A2', 'A3', 'B4', 'B5', 'C6', 'C7', 'D8'],
              isSaving: false,
              onConfirm: () {},
            ),
          ),
        );
        await settle(tester);
      });

      testWidgets('Booking screen fits - $name', (tester) async {
        setScreen(tester, size, scale);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            home: BookingScreen(movie: fakeMovie(3)),
          ),
        );
        await settle(tester);
      });

      testWidgets('Ticket and success screen fit - $name', (tester) async {
        setScreen(tester, size, scale);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            home: BookingSuccessScreen(
              booking: fakeBooking('2099-01-01', id: 12),
            ),
          ),
        );
        await settle(tester);

        await tester.pumpWidget(
          wrap(
            ListView(
              padding: const EdgeInsets.all(24),
              children: [
                TicketCard(
                  booking: fakeBooking('2099-01-01', id: 3),
                  onCancel: () {},
                ),
              ],
            ),
          ),
        );
        await settle(tester);
      });

      testWidgets('Saved and Tickets with data fit - $name', (tester) async {
        setScreen(tester, size, scale);
        await tester.pumpWidget(
          wrap(
            ListView(
              padding: const EdgeInsets.all(24),
              children: [
                FavoritesGrid(
                  movies: fakeMovies,
                  onMovieTap: (_) {},
                  onRemove: (_) {},
                ),
              ],
            ),
          ),
        );
        await settle(tester);

        await tester.pumpWidget(wrap(const FavoritesScreen()));
        await tester.runAsync(() => Future.delayed(Duration.zero));
        await settle(tester);
        expect(find.textContaining('5 movies'), findsOneWidget);

        await tester.pumpWidget(wrap(const TicketsScreen()));
        await tester.runAsync(() => Future.delayed(Duration.zero));
        await settle(tester);
        expect(find.text('Upcoming (2)'), findsOneWidget);
        await tester.tap(find.text('Past (1)'));
        await settle(tester);
      });

      testWidgets('Nearby cinemas list and map fit - $name', (tester) async {
        setScreen(tester, size, scale);
        await tester.pumpWidget(
          wrap(
            Column(
              children: [
                SizedBox(
                  height: 200,
                  child: CinemasMap(
                    controller: MapController(),
                    me: const LatLng(30.04, 31.23),
                    cinemas: fakeCinemas,
                    selectedIndex: 2,
                    onCinemaTap: (_) {},
                  ),
                ),
                Expanded(
                  child: CinemaList(
                    cinemas: fakeCinemas,
                    selectedIndex: 2,
                    onSelect: (_) {},
                    onDirections: (_) {},
                    padding: const EdgeInsets.all(24),
                  ),
                ),
              ],
            ),
          ),
        );
        await settle(tester);
      });

      testWidgets('Location problems fit - $name', (tester) async {
        setScreen(tester, size, scale);
        for (final problem in LocationProblem.values) {
          await tester.pumpWidget(
            wrap(
              LocationProblemView(
                problem: problem,
                onRetry: () {},
                onOpenSettings: () {},
              ),
            ),
          );
          await settle(tester);
        }
      });

      testWidgets('Booking with nearby cinemas fits - $name', (tester) async {
        setScreen(tester, size, scale);
        await tester.pumpWidget(
          wrap(
            ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const CinemaSourceNote(finding: true, nearby: false),
                const CinemaSourceNote(finding: false, nearby: false),
                const CinemaSourceNote(finding: false, nearby: true),
                CinemaPicker(
                  cinemas: fakeCinemas.take(6).toList(),
                  selectedIndex: 0,
                  onSelected: (_) {},
                ),
              ],
            ),
          ),
        );
        await settle(tester);
      });
    }
  }

  // A bar at the bottom must stay a bar, not cover the whole screen.
  for (final entry in sizes.entries) {
    testWidgets('Bottom bars stay small - ${entry.key}', (tester) async {
      setScreen(tester, entry.value, 1.3);
      final bars = <Widget>[
        BookBar(onBook: () {}),
        BookingBottomBar(
          seats: const ['A1'],
          isSaving: false,
          onConfirm: () {},
        ),
      ];
      for (final bar in bars) {
        await tester.pumpWidget(wrap(const SizedBox(), bottom: bar));
        await settle(tester);
        final height = tester.getSize(find.byWidget(bar)).height;
        expect(height, lessThan(entry.value.height / 3));
      }
    });
  }
}

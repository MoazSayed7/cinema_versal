# Cinema Versal 🎬

A Flutter app to find movies, find the cinemas near you and book your seats.

University project: the app uses an **API**, **GPS** and a **database**.

> **Note on the code style**
>
> This is a university assignment, and it is written **on purpose at a beginner
> level** so it matches what the course teaches: `StatefulWidget` + `setState`,
> simple classes, services called straight from the screens.
>
> It is **not** how I build production apps. In real projects I use Clean
> Architecture (data / domain / presentation layers), state management with
> Bloc/Cubit, dependency injection, repositories, proper error handling and
> a CI/CD pipeline.

## Features

| Tab | What it does |
|---|---|
| **Home** | Movies in cinemas now + coming soon, filter by genre |
| **Search** | Search any movie by title (while typing), or browse by genre |
| **Cinemas** | Your location on a map + the cinemas around you, with directions |
| **Saved** | Movies you saved with the heart button |
| **Tickets** | Your bookings (upcoming / past), cancel a ticket |

Movie details show the story, cast, rating and trailer.
Booking: pick a cinema → day → show time → seats, then you get a ticket.

## API, GPS and database

| Requirement | What we use | Where in the code |
|---|---|---|
| **API** | [TMDB](https://www.themoviedb.org/) — movies, search, details, cast, trailers | `lib/services/api_service.dart` |
| **GPS** | `geolocator` gets the phone's position. The cinemas around it come from OpenStreetMap ([Nominatim](https://nominatim.org/)), shown on a `flutter_map` map | `lib/services/location_service.dart`, `lib/services/cinema_service.dart` |
| **Database** | SQLite (`sqflite`) — tables `favorites` and `bookings` | `lib/services/db_helper.dart` |

The location permission handles every case: location off, "Don't allow",
blocked forever (opens the settings, then tries again by itself when you come back),
and iPhone restricted. The booking screen never shows the permission popup;
without location it uses a sample list of cinemas.

## Setup

1. Install [Flutter](https://docs.flutter.dev/get-started/install) (3.50 or newer, Dart 3.14).
2. Get a free TMDB API key: create an account on themoviedb.org →
   Settings → API → "API Key".
3. Copy `lib/secret.example.dart` to `lib/secret.dart` and put your key in it.
   `secret.dart` is in `.gitignore`, so the key never goes to git.
4. Run:

```bash
flutter pub get
flutter run
```

On an emulator, set a location first (Extended controls → Location),
otherwise the Cinemas tab can't find you.

## Download the Android app

Every push to `main` builds the app with GitHub Actions
(`.github/workflows/android.yml`): it checks the code, runs the tests,
builds the APK and puts it on the **Releases** page.
Open the latest release on your phone, download the `.apk` and install it.

The workflow needs the TMDB key as a repository secret named `TMDB_API_KEY`
(Settings → Secrets and variables → Actions).

## Project structure

```
lib/
  main.dart            app start + theme
  models/              data classes (Movie, Booking, Cinema...)
  services/            API, GPS, cinemas search, SQLite
  screens/<name>/      one folder per screen
    <name>_screen.dart the screen
    widgets/           small widgets of that screen, one per file
  widgets/             widgets used by many screens
  theme/               colors, text styles, sizes for phones/tablets
  utils/               small helpers (dates, switching tabs)
```

State is kept simple: `StatefulWidget` + `setState`, and `FutureBuilder`
for data that loads.

## Tests

```bash
flutter test
```

- `db_helper_test.dart` — favorites and bookings really saved in SQLite
- `location_service_test.dart` — every location permission case, with a fake GPS
- `cinema_test.dart` — reading the cinemas from OpenStreetMap
- `responsive_test.dart` — every screen on 8 sizes (small phone → tablet,
  portrait and landscape) with normal and big text: no overflow

## Credits

- Movie data and images: [TMDB](https://www.themoviedb.org/).
  This product uses the TMDB API but is not endorsed or certified by TMDB.
- Maps and cinemas: © [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors.

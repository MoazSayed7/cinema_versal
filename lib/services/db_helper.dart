import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/booking.dart';
import '../models/movie.dart';

/// Everything about the local SQLite database lives here.
/// Tables:
///   favorites - movies the user saved (the heart button)
///   bookings  - tickets the user booked
class DbHelper {
  static Database? _db;

  /// Only the tests set this (to use a database in memory).
  static String? testPath;

  /// Goes up by 1 every time we change the database.
  /// The Saved and Tickets tabs listen to it, so they reload by themselves.
  static final ValueNotifier<int> changes = ValueNotifier(0);

  /// Opens the database the first time, then reuses it.
  static Future<Database> get database async {
    if (_db != null) return _db!;

    final path = testPath ?? join(await getDatabasesPath(), 'cinema_versal.db');
    _db = await openDatabase(
      path,
      version: 1,
      // Runs only once, when the database file is created
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE favorites (
            id INTEGER PRIMARY KEY,
            title TEXT NOT NULL,
            overview TEXT,
            poster_path TEXT,
            backdrop_path TEXT,
            rating REAL,
            release_date TEXT,
            genre_ids TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE bookings (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            movie_id INTEGER NOT NULL,
            movie_title TEXT NOT NULL,
            poster_path TEXT,
            cinema_name TEXT NOT NULL,
            date TEXT NOT NULL,
            time TEXT NOT NULL,
            seats TEXT NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  /// Closes the database (used by the tests).
  static Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  static void _notifyChange() {
    changes.value++;
  }

  // ===================== FAVORITES =====================

  static Future<void> addFavorite(Movie movie) async {
    final db = await database;
    // replace = if it's already saved, just overwrite it
    await db.insert(
      'favorites',
      movie.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _notifyChange();
  }

  static Future<void> removeFavorite(int movieId) async {
    final db = await database;
    await db.delete('favorites', where: 'id = ?', whereArgs: [movieId]);
    _notifyChange();
  }

  static Future<bool> isFavorite(int movieId) async {
    final db = await database;
    final rows = await db.query(
      'favorites',
      where: 'id = ?',
      whereArgs: [movieId],
    );
    return rows.isNotEmpty;
  }

  static Future<List<Movie>> getFavorites() async {
    final db = await database;
    // rowid DESC = the last saved movie comes first
    final rows = await db.query('favorites', orderBy: 'rowid DESC');
    return rows.map((row) => Movie.fromDbMap(row)).toList();
  }

  // ===================== BOOKINGS =====================

  /// Saves a booking and returns it with its new id.
  static Future<Booking> addBooking(Booking booking) async {
    final db = await database;
    final map = booking.toDbMap()..remove('id'); // SQLite makes the id
    final id = await db.insert('bookings', map);
    _notifyChange();
    return Booking.fromDbMap({...map, 'id': id});
  }

  static Future<void> deleteBooking(int id) async {
    final db = await database;
    await db.delete('bookings', where: 'id = ?', whereArgs: [id]);
    _notifyChange();
  }

  /// All bookings, the nearest show first.
  static Future<List<Booking>> getBookings() async {
    final db = await database;
    final rows = await db.query('bookings', orderBy: 'date ASC, id ASC');
    return rows.map((row) => Booking.fromDbMap(row)).toList();
  }

  /// Seats the user already booked for this exact show
  /// (same movie, cinema, day and time) - so they can't book them twice.
  static Future<List<String>> getBookedSeats({
    required int movieId,
    required String cinemaName,
    required String date,
    required String time,
  }) async {
    final db = await database;
    final rows = await db.query(
      'bookings',
      columns: ['seats'],
      where: 'movie_id = ? AND cinema_name = ? AND date = ? AND time = ?',
      whereArgs: [movieId, cinemaName, date, time],
    );
    final seats = <String>[];
    for (final row in rows) {
      seats.addAll((row['seats'] as String).split(','));
    }
    return seats;
  }
}

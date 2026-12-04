// Database tests: favorites and bookings really go in and out of SQLite.
// sqflite_common_ffi runs SQLite on the computer, so no phone is needed.

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:cinema_versal/models/booking.dart';
import 'package:cinema_versal/models/movie.dart';
import 'package:cinema_versal/services/db_helper.dart';

Movie makeMovie(int id) => Movie(
  id: id,
  title: 'Movie $id',
  overview: 'Story $id',
  posterPath: '/poster$id.jpg',
  backdropPath: null,
  rating: 7.5,
  releaseDate: '2026-01-01',
  genreIds: [28, 18],
);

Booking makeBooking({
  String date = '2099-01-01',
  String time = '6:30 PM',
  List<String> seats = const ['D4', 'D5'],
}) => Booking(
  movieId: 1,
  movieTitle: 'Movie 1',
  posterPath: null,
  cinemaName: 'Galaxy',
  date: date,
  time: time,
  seats: seats,
);

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  // a fresh empty database for every test
  setUp(() => DbHelper.testPath = inMemoryDatabasePath);
  tearDown(() => DbHelper.close());

  group('Favorites', () {
    test('add, check and get back', () async {
      await DbHelper.addFavorite(makeMovie(1));

      expect(await DbHelper.isFavorite(1), true);
      expect(await DbHelper.isFavorite(2), false);

      final list = await DbHelper.getFavorites();
      expect(list.length, 1);
      expect(list.first.title, 'Movie 1');
      expect(list.first.genreIds, [28, 18]);
    });

    test('saving the same movie twice keeps one row', () async {
      await DbHelper.addFavorite(makeMovie(1));
      await DbHelper.addFavorite(makeMovie(1));
      expect((await DbHelper.getFavorites()).length, 1);
    });

    test('last saved comes first', () async {
      await DbHelper.addFavorite(makeMovie(1));
      await DbHelper.addFavorite(makeMovie(2));
      final ids = (await DbHelper.getFavorites()).map((m) => m.id);
      expect(ids, [2, 1]);
    });

    test('remove', () async {
      await DbHelper.addFavorite(makeMovie(1));
      await DbHelper.removeFavorite(1);
      expect(await DbHelper.isFavorite(1), false);
    });
  });

  group('Bookings', () {
    test('add gives an id and the seats come back as a list', () async {
      final saved = await DbHelper.addBooking(makeBooking());
      expect(saved.id, isNotNull);
      expect(saved.code, startsWith('CV-'));

      final list = await DbHelper.getBookings();
      expect(list.length, 1);
      expect(list.first.seats, ['D4', 'D5']);
    });

    test('nearest show comes first', () async {
      await DbHelper.addBooking(makeBooking(date: '2099-03-01'));
      await DbHelper.addBooking(makeBooking(date: '2099-01-01'));
      final dates = (await DbHelper.getBookings()).map((b) => b.date);
      expect(dates, ['2099-01-01', '2099-03-01']);
    });

    test('booked seats only for the same show', () async {
      await DbHelper.addBooking(makeBooking(seats: ['A1']));
      await DbHelper.addBooking(makeBooking(seats: ['B2', 'B3']));
      await DbHelper.addBooking(makeBooking(time: '9:45 PM', seats: ['F8']));

      final seats = await DbHelper.getBookedSeats(
        movieId: 1,
        cinemaName: 'Galaxy',
        date: '2099-01-01',
        time: '6:30 PM',
      );
      expect(seats, unorderedEquals(['A1', 'B2', 'B3']));
    });

    test('delete', () async {
      final saved = await DbHelper.addBooking(makeBooking());
      await DbHelper.deleteBooking(saved.id!);
      expect(await DbHelper.getBookings(), isEmpty);
    });

    test('isPast', () {
      expect(makeBooking(date: '2000-01-01').isPast, true);
      expect(makeBooking(date: '2099-01-01').isPast, false);
    });
  });

  test('every change tells the screens to reload', () async {
    final before = DbHelper.changes.value;
    await DbHelper.addFavorite(makeMovie(1));
    await DbHelper.addBooking(makeBooking());
    expect(DbHelper.changes.value, before + 2);
  });
}

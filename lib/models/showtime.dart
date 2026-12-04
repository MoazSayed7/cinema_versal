import '../utils/date_text.dart';

/// One show time, e.g. 6:30 PM.
/// TMDB has no real show times, so every cinema uses the same 3 times.
class Showtime {
  final String label; // "6:30 PM"
  final int hour; // 18
  final int minute; // 30

  const Showtime(this.label, this.hour, this.minute);

  /// False if the show already started (only matters for today).
  bool isAvailableOn(DateTime day) {
    final start = DateTime(day.year, day.month, day.day, hour, minute);
    return start.isAfter(DateTime.now());
  }
}

const List<Showtime> showtimes = [
  Showtime('3:00 PM', 15, 0),
  Showtime('6:30 PM', 18, 30),
  Showtime('9:45 PM', 21, 45),
];

/// The 5 days you can book. Starts today, or on the release day
/// if the movie is not out yet (pre-booking).
List<DateTime> bookingDays({DateTime? from}) {
  var start = DateText.today();
  if (from != null && from.isAfter(start)) start = from;
  return List.generate(5, (i) => start.add(Duration(days: i)));
}

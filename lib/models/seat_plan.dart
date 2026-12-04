import 'dart:math';

/// The cinema hall: 6 rows (A-F) x 8 seats.
class SeatPlan {
  static const List<String> rows = ['A', 'B', 'C', 'D', 'E', 'F'];
  static const int seatsPerRow = 8;

  /// Seats taken by "other people".
  /// We have no real cinema system, so we pick 8 random seats.
  /// The same show always gets the same seats (same seed = same "random").
  static Set<String> fakeTakenSeats(int seed) {
    final random = Random(seed);
    final taken = <String>{};
    while (taken.length < 8) {
      final row = rows[random.nextInt(rows.length)];
      final number = random.nextInt(seatsPerRow) + 1;
      taken.add('$row$number');
    }
    return taken;
  }
}

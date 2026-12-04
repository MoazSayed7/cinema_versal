/// Turns dates into short text for the UI, e.g. "Dec 12" or "Fri, Dec 4".
/// (Written by hand so we don't need an extra package.)
class DateText {
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  /// "Dec 12"
  static String monthDay(DateTime date) =>
      '${_months[date.month - 1]} ${date.day}';

  /// "Fri"
  static String weekday(DateTime date) => _weekdays[date.weekday - 1];

  /// "Fri, Dec 4"
  static String full(DateTime date) => '${weekday(date)}, ${monthDay(date)}';

  /// "2026-12-04" - the format we save in the database.
  /// This format sorts correctly as text (older dates come first).
  static String forDb(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  /// Today without the time, e.g. 2026-12-04 00:00.
  static DateTime today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }
}

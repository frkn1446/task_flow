// A value object with final fields; the lint only wants `@immutable`,
// which would need an extra package (meta) for no gain.
// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

/// A calendar day (year, month, day) without time or zone, serialised as
/// `'YYYY-MM-DD'` (DATA_MODEL §1, ENGINES §0).
///
/// Arithmetic goes through UTC `DateTime`s so daylight-saving shifts can
/// never skip or repeat a day.
final class LogicalDate implements Comparable<LogicalDate> {
  /// Creates a date; throws [ArgumentError] when it does not exist
  /// (e.g. 2026-02-30).
  factory(int year, int month, int day) {
    if (!_exists(year, month, day)) {
      throw ArgumentError('Invalid date: $year-$month-$day');
    }
    return LogicalDate._(year, month, day);
  }

  const new _(this.year, this.month, this.day);

  /// Takes the calendar fields of [value] as they are (no zone conversion).
  factory fromDateTime(DateTime value) =>
      LogicalDate._(value.year, value.month, value.day);

  /// Parses `'YYYY-MM-DD'`; throws [FormatException] otherwise.
  factory parse(String text) {
    final match = _pattern.firstMatch(text);
    if (match == null) {
      throw FormatException('Expected YYYY-MM-DD', text);
    }
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    if (!_exists(year, month, day)) {
      throw FormatException('Date does not exist', text);
    }
    return LogicalDate._(year, month, day);
  }

  static bool _exists(int year, int month, int day) {
    final check = DateTime.utc(year, month, day);
    return year >= 1 &&
        year <= 9999 &&
        check.year == year &&
        check.month == month &&
        check.day == day;
  }

  static final _pattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  final int year;
  final int month;
  final int day;

  /// ISO weekday: Monday = 1 … Sunday = 7.
  int get weekday => _utc.weekday;

  DateTime get _utc => DateTime.utc(year, month, day);

  /// The date [days] days later (earlier when negative).
  LogicalDate addDays(int days) {
    final moved = DateTime.utc(year, month, day + days);
    return LogicalDate._(moved.year, moved.month, moved.day);
  }

  /// Whole days from [other] to this date (positive when this is later).
  int daysSince(LogicalDate other) => _utc.difference(other._utc).inDays;

  /// The `'YYYY-MM-DD'` form stored in the database.
  String toIso() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  bool isBefore(LogicalDate other) => compareTo(other) < 0;

  bool isAfter(LogicalDate other) => compareTo(other) > 0;

  @override
  int compareTo(LogicalDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      other is LogicalDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIso();
}

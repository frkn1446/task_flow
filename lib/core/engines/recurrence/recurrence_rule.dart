// A value object with final fields; the lint only wants `@immutable`,
// which would need an extra package (meta) for no gain.
// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

import 'dart:convert';

/// The kinds of repeat rule (ENGINES §2).
enum RuleType {
  daily('daily'),
  weekdays('weekdays'),
  weekends('weekends'),
  weekly('weekly'),
  everyNDays('every_n_days'),
  monthlyDay('monthly_day'),
  timesPerWeek('times_per_week');

  new(this.json);

  /// The `type` value in the stored JSON.
  final String json;
}

/// A repeat rule (`routines.rule`, ENGINES §2). Build one with the named
/// factories; stored as JSON through [toJson] / [RecurrenceRule.fromJson].
final class RecurrenceRule {
  const new _(this.type, {this.days = const {}, this.n = 0, this.value = 0});

  /// Every day.
  const new daily() : this._(RuleType.daily);

  /// Monday to Friday.
  const new weekdays() : this._(RuleType.weekdays);

  /// Saturday and Sunday.
  const new weekends() : this._(RuleType.weekends);

  /// On the given ISO weekdays (Monday = 1 … Sunday = 7).
  factory weekly(Iterable<int> days) {
    final set = days.toSet();
    if (set.isEmpty || set.any((d) => d < 1 || d > 7)) {
      throw ArgumentError('weekly needs weekdays 1..7: $days');
    }
    return RecurrenceRule._(RuleType.weekly, days: Set.unmodifiable(set));
  }

  /// Every [n] days, counted from the routine's start date.
  factory everyNDays(int n) {
    if (n < 1) throw ArgumentError('every_n_days needs n >= 1: $n');
    return RecurrenceRule._(RuleType.everyNDays, n: n);
  }

  /// On day [day] of every month; 29..31 fall on the last day of shorter
  /// months.
  factory monthlyDay(int day) {
    if (day < 1 || day > 31) {
      throw ArgumentError('monthly_day needs 1..31: $day');
    }
    return RecurrenceRule._(RuleType.monthlyDay, value: day);
  }

  /// [count] times in every ISO week (Monday start), on any day.
  factory timesPerWeek(int count) {
    if (count < 1 || count > 7) {
      throw ArgumentError('times_per_week needs 1..7: $count');
    }
    return RecurrenceRule._(RuleType.timesPerWeek, value: count);
  }

  /// Reads the stored JSON map; throws [FormatException] when it is not a
  /// valid rule.
  factory fromJson(Map<String, Object?> json) {
    final type = json['type'];
    try {
      return switch (type) {
        'daily' => const RecurrenceRule.daily(),
        'weekdays' => const RecurrenceRule.weekdays(),
        'weekends' => const RecurrenceRule.weekends(),
        'weekly' => RecurrenceRule.weekly((json['days']! as List).cast<int>()),
        'every_n_days' => RecurrenceRule.everyNDays(json['n']! as int),
        'monthly_day' => RecurrenceRule.monthlyDay(json['day']! as int),
        'times_per_week' => RecurrenceRule.timesPerWeek(json['count']! as int),
        _ => throw FormatException('Unknown rule type', type),
      };
    } on FormatException {
      rethrow;
    } on Object catch (error) {
      throw FormatException('Invalid repeat rule: $error', json);
    }
  }

  /// Reads the JSON text kept in the database.
  factory parse(String text) {
    final decoded = jsonDecode(text);
    if (decoded is! Map<String, Object?>) {
      throw FormatException('A repeat rule is a JSON object', text);
    }
    return RecurrenceRule.fromJson(decoded);
  }

  final RuleType type;

  /// `weekly`: the ISO weekdays.
  final Set<int> days;

  /// `every_n_days`: the interval.
  final int n;

  /// `monthly_day`: the day of the month; `times_per_week`: the count.
  final int value;

  Map<String, Object?> toJson() => switch (type) {
    RuleType.weekly => {'type': type.json, 'days': days.toList()..sort()},
    RuleType.everyNDays => {'type': type.json, 'n': n},
    RuleType.monthlyDay => {'type': type.json, 'day': value},
    RuleType.timesPerWeek => {'type': type.json, 'count': value},
    _ => {'type': type.json},
  };

  /// The JSON text for the database.
  String encode() => jsonEncode(toJson());

  @override
  bool operator ==(Object other) =>
      other is RecurrenceRule && other.encode() == encode();

  @override
  int get hashCode => encode().hashCode;

  @override
  String toString() => encode();
}

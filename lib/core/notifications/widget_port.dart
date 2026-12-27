// Value objects with final fields; `@immutable` would need package:meta.
// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

import 'dart:convert';

import 'package:flutter/services.dart';

const _minuteMs = 60000;

/// One line of the Bugün widget: a routine or a task that is open today.
class WidgetJob {
  const new({
    required this.key,
    required this.title,
    this.detail = '',
    this.leftMin = 0,
    this.overdue = false,
    this.plannedMs = 0,
    this.elapsedMs = 0,
  });

  /// `task:<id>` or `routine:<id>`.
  final String key;
  final String title;

  /// The quiet text under the title.
  final String detail;

  /// What is left of it; 0 without an estimate and while its timer runs
  /// (then [WidgetSnapshot.runEndAt] says it).
  final int leftMin;

  /// Past its deadline.
  final bool overdue;

  /// What its timer would show when started or resumed.
  final int plannedMs;
  final int elapsedMs;

  Map<String, Object?> toMap() => {
    'key': key,
    'title': title,
    'detail': detail,
    'leftMin': leftMin,
    'overdue': overdue,
    'plannedMs': plannedMs,
    'elapsedMs': elapsedMs,
  };
}

/// What the home screen widgets show (DNT-34 F). It holds facts that stay
/// true while the clock moves on (what is left, when a running item is used
/// up, when the day turns tight), never "now": the Android side works the
/// hour of the end and the colour out at any moment, also with the app
/// closed. `WidgetState.kt` follows the same rules as [finishAt],
/// [remainingAt], [tooFullAt] and [statusAt].
class WidgetSnapshot {
  const new({
    required this.jobs,
    required this.texts,
    this.next,
    this.restMin = 0,
    this.runEndAt = 0,
    this.tightAt = 0,
    this.overdueElsewhere = false,
    this.dayEndsAt = 0,
    this.clock12 = false,
  });

  /// Open routines, then the tasks of today, in the order of Bugün.
  final List<WidgetJob> jobs;

  /// The first of "Projelerden sıradaki", for when [jobs] is empty.
  final WidgetJob? next;

  /// Minutes left of everything but the item whose timer runs.
  final int restMin;

  /// When the estimate of the item whose timer runs is used up; 0 without.
  final int runEndAt;

  /// From when on the open work no longer fits today; 0 = never.
  final int tightAt;

  /// Something that is not among [jobs] is past its deadline.
  final bool overdueElsewhere;

  /// When the logical day ends: everything is worked out again then.
  final int dayEndsAt;
  final bool clock12;

  /// The words the widgets put together (all from the ARB files).
  final Map<String, String> texts;

  static int _floor(int ms) => ms ~/ _minuteMs * _minuteMs;
  static int _ceil(int ms) => _floor(ms + _minuteMs - 1);

  /// Minutes left at [nowMs], the running item included.
  int remainingAt(int nowMs) {
    final left = runEndAt - nowMs;
    return restMin + (left <= 0 ? 0 : (left + _minuteMs - 1) ~/ _minuteMs);
  }

  /// When everything is done, seen from [nowMs].
  int finishAt(int nowMs) =>
      (runEndAt > nowMs ? _ceil(runEndAt) : _floor(nowMs)) +
      restMin * _minuteMs;

  /// Whether the open work no longer fits today at [nowMs]. The time line of
  /// "Bugün" is red then and only then; a late job is red in its own row
  /// (DNT-36).
  bool tooFullAt(int nowMs) => tightAt > 0 && nowMs >= tightAt;

  /// `tight` | `open` | `done`: the state of the status widget at [nowMs].
  String statusAt(int nowMs) {
    if (overdueElsewhere || jobs.any((j) => j.overdue)) return 'tight';
    if (tooFullAt(nowMs)) return 'tight';
    return jobs.isEmpty ? 'done' : 'open';
  }

  Map<String, Object?> toMap() => {
    'jobs': [for (final j in jobs) j.toMap()],
    'next': next?.toMap(),
    'restMin': restMin,
    'runEndAt': runEndAt,
    'tightAt': tightAt,
    'overdueElsewhere': overdueElsewhere,
    'dayEndsAt': dayEndsAt,
    'clock12': clock12,
    'texts': texts,
  };

  String get _json => jsonEncode(toMap());

  @override
  bool operator ==(Object other) =>
      other is WidgetSnapshot && other._json == _json;

  @override
  int get hashCode => _json.hashCode;
}

/// The layer that hands a snapshot to the Android widgets.
abstract interface class WidgetPort {
  Future<void> update(WidgetSnapshot snapshot);
}

/// Talks to `WidgetChannel.kt`.
class ChannelWidgetPort implements WidgetPort {
  const new();

  static const _channel = MethodChannel('task_flow/widgets');

  /// The snapshot travels as JSON text: the same bytes are stored.
  @override
  Future<void> update(WidgetSnapshot snapshot) =>
      _channel.invokeMethod<void>('update', snapshot._json);

  /// Test hook: the snapshot the widgets hold now, as JSON text.
  Future<String?> stored() => _channel.invokeMethod<String>('stored');

  /// Test hook: what the widgets show right now (rows, timer, texts).
  Future<Map<String, Object?>> shown() async =>
      await _channel.invokeMapMethod<String, Object?>('shown') ?? const {};

  /// Test hook: a tap on a widget; `false` when it was not taken (a second
  /// tap on something already on its way). An unknown [surface] makes the
  /// job fail in Dart.
  Future<bool> tap(
    String action, {
    String arg = '',
    String surface = 'widget',
  }) async =>
      await _channel.invokeMethod<bool>('tap', {
        'surface': surface,
        'action': action,
        'arg': arg,
      }) ??
      false;
}

/// A port that does nothing: platforms without widgets.
class NoopWidgetPort implements WidgetPort {
  const new();

  @override
  Future<void> update(WidgetSnapshot snapshot) async {}
}

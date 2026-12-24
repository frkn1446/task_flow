import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';

part 'routine_log.freezed.dart';

/// A step added for one run only (ROADMAP 1.5.5).
final class ExtraStep {
  const new({required this.id, required this.title, this.durationSec});

  factory fromJson(Map<String, Object?> json) => ExtraStep(
    id: json['id']! as String,
    title: json['title']! as String,
    durationSec: json['duration'] as int?,
  );

  final String id;
  final String title;
  final int? durationSec;

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    if (durationSec != null) 'duration': durationSec,
  };
}

/// How far a chain run got (`routine_logs.step_progress`): the steps done
/// and skipped, one-off extra steps, and changed durations.
final class StepProgress {
  const new({
    this.done = const [],
    this.skipped = const [],
    this.extras = const [],
    this.durations = const {},
    this.markMs = 0,
  });

  factory parse(String? text) {
    if (text == null || text.isEmpty) return empty;
    final json = jsonDecode(text);
    if (json is! Map<String, Object?>) {
      throw FormatException('Step progress is a JSON object', text);
    }
    return StepProgress(
      done: (json['done'] as List?)?.cast<String>() ?? const [],
      skipped: (json['skipped'] as List?)?.cast<String>() ?? const [],
      extras: [
        for (final e in (json['extras'] as List?) ?? const [])
          ExtraStep.fromJson((e as Map).cast<String, Object?>()),
      ],
      durations: (json['durations'] as Map?)?.cast<String, int>() ?? const {},
      markMs: json['mark'] as int? ?? 0,
    );
  }

  /// The empty progress.
  static const empty = StepProgress();

  /// Ids of the steps finished, in the order they were.
  final List<String> done;

  /// Ids of the steps skipped.
  final List<String> skipped;

  /// Steps added for this run only.
  final List<ExtraStep> extras;

  /// Step id → changed duration in seconds, for this run only.
  final Map<String, int> durations;

  /// The worked time of the routine that day (ms) at which the current step
  /// began (DNT-34): the time of the step is what was worked since, so it
  /// survives leaving the screen, a killed app and a reboot.
  final int markMs;

  bool get isEmpty =>
      done.isEmpty && skipped.isEmpty && extras.isEmpty && durations.isEmpty;

  StepProgress copyWith({
    List<String>? done,
    List<String>? skipped,
    List<ExtraStep>? extras,
    Map<String, int>? durations,
    int? markMs,
  }) => StepProgress(
    done: done ?? this.done,
    skipped: skipped ?? this.skipped,
    extras: extras ?? this.extras,
    durations: durations ?? this.durations,
    markMs: markMs ?? this.markMs,
  );

  String encode() => jsonEncode({
    'done': done,
    'skipped': skipped,
    'extras': [for (final e in extras) e.toJson()],
    'durations': durations,
    if (markMs > 0) 'mark': markMs,
  });
}

/// The explicit result of a routine on one day (DATA_MODEL §4).
@freezed
abstract class RoutineLog with _$RoutineLog {
  const factory({
    required String id,
    required String routineId,
    required LogicalDate date,
    required RoutineOutcome outcome,
    DateTime? completedAt,
    @Default(StepProgress.empty) StepProgress progress,
  }) = _RoutineLog;
}

/// Storage names of [RoutineOutcome] (`routine_logs.outcome`).
extension RoutineOutcomeStorage on RoutineOutcome {
  String get storageName => switch (this) {
    RoutineOutcome.done => 'done',
    RoutineOutcome.notNeeded => 'not_needed',
    RoutineOutcome.skipped => 'skipped',
    RoutineOutcome.missed => 'missed',
  };

  static RoutineOutcome fromStorage(String value) =>
      RoutineOutcome.values.firstWhere(
        (o) => o.storageName == value,
        orElse: () => throw FormatException('Unknown outcome "$value"'),
      );
}

// A value object with final fields; `@immutable` would need package:meta.
// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

import 'package:flutter/services.dart';

/// What the home screen widgets show, as plain texts and numbers (the
/// Android widgets only draw it; ROADMAP 4.4). Colours are ARGB ints.
class WidgetSnapshot {
  const new({
    required this.background,
    required this.foreground,
    required this.accent,
    required this.suggestTitle,
    required this.suggestText,
    required this.budgetTitle,
    required this.budgetText,
    required this.budgetFraction,
    required this.todayTitle,
    required this.todayItems,
    required this.paceTitle,
    required this.paceText,
    required this.routinesTitle,
    required this.routinesText,
    required this.emptyText,
    this.status = 'open',
    this.dayEndsAt = 0,
  });

  final int background;
  final int foreground;
  final int accent;
  final String suggestTitle;
  final String suggestText;
  final String budgetTitle;
  final String budgetText;
  final double budgetFraction;
  final String todayTitle;

  /// Open tasks of today: `(id, title)`.
  final List<({String id, String title})> todayItems;
  final String paceTitle;
  final String paceText;
  final String routinesTitle;
  final String routinesText;
  final String emptyText;

  /// The day's state for the status widget: `open` | `done` | `tight`
  /// (`DayStatus.storageName`, DECISIONS C39).
  final String status;

  /// When the logical day ends (epoch ms): the widgets are worked out
  /// again then, even with the app closed.
  final int dayEndsAt;

  Map<String, Object?> toMap() => {
    'background': background,
    'foreground': foreground,
    'accent': accent,
    'suggestTitle': suggestTitle,
    'suggestText': suggestText,
    'budgetTitle': budgetTitle,
    'budgetText': budgetText,
    'budgetFraction': budgetFraction,
    'todayTitle': todayTitle,
    'todayItems': [
      for (final i in todayItems) {'id': i.id, 'title': i.title},
    ],
    'paceTitle': paceTitle,
    'paceText': paceText,
    'routinesTitle': routinesTitle,
    'routinesText': routinesText,
    'emptyText': emptyText,
    'status': status,
    'dayEndsAt': dayEndsAt,
  };

  @override
  bool operator ==(Object other) =>
      other is WidgetSnapshot && _same(other.toMap(), toMap());

  @override
  int get hashCode => Object.hashAll(toMap().values.map((v) => '$v'));

  static bool _same(Map<String, Object?> a, Map<String, Object?> b) =>
      a.toString() == b.toString();
}

/// The layer that hands a snapshot to the Android widgets.
abstract interface class WidgetPort {
  Future<void> update(WidgetSnapshot snapshot);
}

/// Talks to `WidgetChannel.kt`.
class ChannelWidgetPort implements WidgetPort {
  const new();

  static const _channel = MethodChannel('task_flow/widgets');

  @override
  Future<void> update(WidgetSnapshot snapshot) =>
      _channel.invokeMethod<void>('update', snapshot.toMap());

  /// Test hook: the snapshot the widgets hold now, as JSON text.
  Future<String?> stored() => _channel.invokeMethod<String>('stored');
}

/// A port that does nothing: platforms without widgets.
class NoopWidgetPort implements WidgetPort {
  const new();

  @override
  Future<void> update(WidgetSnapshot snapshot) async {}
}

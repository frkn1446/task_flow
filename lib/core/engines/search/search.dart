// Value objects with final fields; see the other engines.
// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/format/turkish_case.dart';

/// What can be found.
enum SearchKind { task, project, routine, checklistItem }

/// State of a task for the status filter.
enum SearchStatus { open, done, waiting }

/// One searchable thing, built by the data layer.
final class SearchItem {
  const new({
    required this.kind,
    required this.id,
    required this.title,
    this.body,
    this.parent,
    this.status,
    this.estimateMin,
    this.priority,
    this.deadline,
    this.contextMask,
  });

  final SearchKind kind;
  final String id;
  final String title;

  /// Notes or description.
  final String? body;

  /// The project of a task, the task of a step.
  final String? parent;

  // Task fields the filters look at:
  final SearchStatus? status;
  final int? estimateMin;

  /// Canonical 1–4 (ENGINES §9).
  final int? priority;
  final LogicalDate? deadline;
  final int? contextMask;
}

/// The deadline filter.
enum DueFilter { overdue, today, next7days, none }

/// Quick filters of the search (ROADMAP 1.9.4). Every set field must hold;
/// any filter at all limits the result to tasks.
final class SearchFilters {
  const new({
    this.statuses = const {},
    this.maxMinutes,
    this.priorities = const {},
    this.due,
    this.contextBit,
  });

  /// Empty = any status.
  final Set<SearchStatus> statuses;

  /// Tasks with an estimate of at most this many minutes (tasks without an
  /// estimate do not match).
  final int? maxMinutes;

  /// Empty = any priority.
  final Set<int> priorities;
  final DueFilter? due;

  /// One `TaskContext` bit.
  final int? contextBit;

  bool get isEmpty =>
      statuses.isEmpty &&
      maxMinutes == null &&
      priorities.isEmpty &&
      due == null &&
      contextBit == null;

  SearchFilters copyWith({
    Set<SearchStatus>? statuses,
    int? maxMinutes,
    bool clearMaxMinutes = false,
    Set<int>? priorities,
    DueFilter? due,
    bool clearDue = false,
    int? contextBit,
    bool clearContext = false,
  }) => SearchFilters(
    statuses: statuses ?? this.statuses,
    maxMinutes: clearMaxMinutes ? null : maxMinutes ?? this.maxMinutes,
    priorities: priorities ?? this.priorities,
    due: clearDue ? null : due ?? this.due,
    contextBit: clearContext ? null : contextBit ?? this.contextBit,
  );

  @override
  bool operator ==(Object other) =>
      other is SearchFilters &&
      other.statuses.length == statuses.length &&
      other.statuses.containsAll(statuses) &&
      other.maxMinutes == maxMinutes &&
      other.priorities.length == priorities.length &&
      other.priorities.containsAll(priorities) &&
      other.due == due &&
      other.contextBit == contextBit;

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(statuses),
    maxMinutes,
    Object.hashAllUnordered(priorities),
    due,
    contextBit,
  );
}

/// A found item and how well it matched (higher = better).
final class SearchHit {
  const new(this.item, this.score);

  final SearchItem item;
  final int score;
}

/// Folds text for matching: Turkish letter case (`İ` → `i`, `I` → `ı`), so
/// "istanbul" finds "İstanbul".
String foldForSearch(String text) => lowerTr(text).trim();

/// Whether [item] passes [filters] on [today].
bool passesFilters(SearchItem item, SearchFilters filters, LogicalDate today) {
  if (filters.isEmpty) return true;
  if (item.kind != SearchKind.task) return false;
  if (filters.statuses.isNotEmpty && !filters.statuses.contains(item.status)) {
    return false;
  }
  final max = filters.maxMinutes;
  if (max != null && (item.estimateMin == null || item.estimateMin! > max)) {
    return false;
  }
  if (filters.priorities.isNotEmpty &&
      !filters.priorities.contains(item.priority)) {
    return false;
  }
  final bit = filters.contextBit;
  if (bit != null && (item.contextMask ?? 0) & bit == 0) return false;
  final due = filters.due;
  if (due != null) {
    final deadline = item.deadline;
    final ok = switch (due) {
      DueFilter.none => deadline == null,
      DueFilter.overdue =>
        deadline != null &&
            deadline.isBefore(today) &&
            item.status != SearchStatus.done,
      DueFilter.today => deadline != null && deadline == today,
      DueFilter.next7days =>
        deadline != null &&
            !deadline.isBefore(today) &&
            !deadline.isAfter(today.addDays(7)),
    };
    if (!ok) return false;
  }
  return true;
}

/// Finds [items] for [text] under [filters]: every word of the text must
/// occur (anywhere, in any order) in the title, the notes or the parent.
/// Best matches first: title starts with the text, title contains it, then
/// the rest; ties keep the given order. An empty text matches everything
/// that passes the filters (a pure filter list).
List<SearchHit> searchItems(
  Iterable<SearchItem> items,
  String text, {
  required LogicalDate today,
  SearchFilters filters = const SearchFilters(),
}) {
  final folded = foldForSearch(text);
  final words = folded.isEmpty
      ? const <String>[]
      : folded.split(RegExp(r'\s+'));
  final hits = <SearchHit>[];
  for (final item in items) {
    if (!passesFilters(item, filters, today)) continue;
    final title = foldForSearch(item.title);
    final haystack = [
      title,
      foldForSearch(item.body ?? ''),
      foldForSearch(item.parent ?? ''),
    ].join('\n');
    if (!words.every(haystack.contains)) continue;
    var score = 0;
    if (words.isNotEmpty) {
      if (title.startsWith(folded)) {
        score = 300;
      } else if (title.contains(folded)) {
        score = 200;
      } else if (words.every(title.contains)) {
        score = 100;
      }
    }
    hits.add(SearchHit(item, score));
  }
  // Stable: Dart's sort is not, so ties are broken by the original index.
  final order = {for (var i = 0; i < hits.length; i++) hits[i]: i};
  hits.sort((a, b) {
    final byScore = b.score.compareTo(a.score);
    return byScore != 0 ? byScore : order[a]!.compareTo(order[b]!);
  });
  return hits;
}

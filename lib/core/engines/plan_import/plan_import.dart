import 'package:task_flow/core/clock/logical_date.dart';

/// Plan import parser (ENGINES §13): turns pasted indented text into
/// projects, tasks and sub-steps. Pure Dart; never throws on odd input,
/// every problem becomes an [ImportWarning] and the text stays (no data is
/// dropped silently).

/// Energy a task asks for (`[enerji:düşük]`).
enum ImportEnergy { low, medium, high }

/// Where a task can be done (`[bağlam:bilgisayar]`).
enum ImportContext { phone, computer, home, outside }

/// What went wrong on a line.
enum ImportWarningKind {
  /// `[son:…]` is not a real `YYYY-MM-DD` date; the tag stays in the title.
  badDate,

  /// `[0dk]` or more than a day; the tag stays in the title.
  badDuration,

  /// `[enerji:…]` / `[bağlam:…]` with a value that is not known.
  unknownValue,

  /// The same kind of tag twice; the later one stays in the title.
  duplicateTag,

  /// Nothing is left of an item once its tags are taken out; skipped.
  emptyTitle,

  /// A `>` note before any task; skipped.
  orphanNote,

  /// A `#` line without a name; skipped.
  emptyHeading,
}

/// A problem found while reading, with the 1-based [line] it is on.
class ImportWarning {
  const new(this.line, this.kind, this.text);

  final int line;
  final ImportWarningKind kind;

  /// The offending text (the tag, or the line).
  final String text;

  @override
  String toString() => 'line $line: ${kind.name} "$text"';
}

/// One task of the plan.
class ImportedTask {
  const new({
    required this.title,
    required this.line,
    this.steps = const [],
    this.notes,
    this.estimateMin,
    this.priority,
    this.deadline,
    this.energy,
    this.contexts = const {},
    this.targetTotal,
    this.targetUnit,
    this.repeatable = false,
  });

  final String title;

  /// 1-based source line.
  final int line;

  /// Sub-step titles in order.
  final List<String> steps;

  /// The `>` lines joined with line breaks.
  final String? notes;
  final int? estimateMin;

  /// Canonical 1–4 (ENGINES §9).
  final int? priority;
  final LogicalDate? deadline;
  final ImportEnergy? energy;
  final Set<ImportContext> contexts;
  final double? targetTotal;
  final String? targetUnit;
  final bool repeatable;
}

/// Tasks under one `#` heading; [name] is `null` for the tasks that come
/// before any heading.
class ImportedGroup {
  const new({required this.name, required this.pool, required this.tasks});

  final String? name;

  /// The heading carried `[havuz]`.
  final bool pool;
  final List<ImportedTask> tasks;
}

/// The result of [parsePlan].
class PlanImport {
  const new(this.groups, this.warnings);

  final List<ImportedGroup> groups;
  final List<ImportWarning> warnings;

  int get taskCount => groups.fold(0, (sum, g) => sum + g.tasks.length);

  int get stepCount => groups.fold(
    0,
    (sum, g) => sum + g.tasks.fold(0, (s, t) => s + t.steps.length),
  );

  /// No heading and no task: nothing to create.
  bool get isEmpty => groups.isEmpty;
}

/// Reads [text] in the plan format (ENGINES §13):
///
/// ```text
/// # Project [havuz]
/// - Task [25dk] [!yüksek] [10 sayfa] [son:2026-12-20] [enerji:düşük]
///   - Sub-step
///   > Note
/// ```
PlanImport parsePlan(String text) {
  final warnings = <ImportWarning>[];
  final lines = text.split(RegExp(r'\r\n|\r|\n'));
  final entries = <_Entry>[];
  for (final (i, raw) in lines.indexed) {
    final body = raw.trim();
    if (body.isEmpty) continue;
    entries.add(_Entry(i + 1, _indentColumns(raw), body));
  }
  final baseIndent = entries
      .where((e) => !_isHeading(e.body) && !e.body.startsWith('>'))
      .fold<int?>(
        null,
        (min, e) => min == null || e.indent < min ? e.indent : min,
      );

  final groups = <_GroupBuilder>[];
  _GroupBuilder? group;
  _TaskBuilder? task;
  _GroupBuilder ensureGroup() =>
      group ??= (groups..add(_GroupBuilder(null, false))).last;

  for (final entry in entries) {
    final body = entry.body;
    if (_isHeading(body)) {
      final heading = _readHeading(entry, warnings);
      if (heading == null) continue;
      final created = _GroupBuilder(heading.$1, heading.$2);
      group = created;
      groups.add(created);
      task = null;
    } else if (body.startsWith('>')) {
      final note = body.substring(1).trim();
      if (task == null) {
        warnings.add(
          ImportWarning(entry.line, ImportWarningKind.orphanNote, note),
        );
      } else if (note.isNotEmpty) {
        task.notes.add(note);
      }
    } else {
      final level = (entry.indent - (baseIndent ?? 0)) ~/ 2;
      final itemText = body.replaceFirst(_bullet, '').trim();
      if (level >= 1 && task != null) {
        if (itemText.isNotEmpty) task.steps.add(itemText);
        continue;
      }
      final built = _readTask(entry.line, itemText, warnings);
      if (built == null) continue;
      task = built;
      ensureGroup().tasks.add(built);
    }
  }
  return PlanImport([for (final g in groups) g.build()], warnings);
}

class _Entry {
  const new(this.line, this.indent, this.body);

  final int line;
  final int indent;
  final String body;
}

class _GroupBuilder {
  new(this.name, this.pool);

  final String? name;
  final bool pool;
  final tasks = <_TaskBuilder>[];

  ImportedGroup build() => ImportedGroup(
    name: name,
    pool: pool,
    tasks: [for (final t in tasks) t.build()],
  );
}

class _TaskBuilder {
  new(this.title, this.line);

  final String title;
  final int line;
  final steps = <String>[];
  final notes = <String>[];
  int? estimateMin;
  int? priority;
  LogicalDate? deadline;
  ImportEnergy? energy;
  Set<ImportContext>? contexts;
  double? targetTotal;
  String? targetUnit;
  bool repeatable = false;

  ImportedTask build() => ImportedTask(
    title: title,
    line: line,
    steps: List.unmodifiable(steps),
    notes: notes.isEmpty ? null : notes.join('\n'),
    estimateMin: estimateMin,
    priority: priority,
    deadline: deadline,
    energy: energy,
    contexts: contexts ?? const {},
    targetTotal: targetTotal,
    targetUnit: targetUnit,
    repeatable: repeatable,
  );
}

final _bullet = RegExp(r'^(?:[-•–]\s*|\*\s+|\d+[.)]\s+)');
final _headingPattern = RegExp(r'^#{1,6}(?:\s|$)');
final _tagPattern = RegExp(r'\[([^\[\]]*)\]');
final _durationPattern = RegExp(
  r'^(?:(\d+(?:[.,]\d+)?)\s*(?:saat|sa))?\s*(?:(\d+)\s*(?:dakika|dak|dk))?$',
);
final _targetPattern = RegExp(r'^(\d+(?:[.,]\d+)?)\s+([^\d\s:][^:]{0,19})$');

bool _isHeading(String body) => _headingPattern.hasMatch(body);

/// Leading white space in columns: a tab counts as two spaces.
int _indentColumns(String raw) {
  var columns = 0;
  for (final unit in raw.codeUnits) {
    if (unit == 0x20) {
      columns++;
    } else if (unit == 0x09) {
      columns += 2;
    } else {
      break;
    }
  }
  return columns;
}

/// Lower case without Turkish marks, so `Yüksek`, `YÜKSEK` and `yuksek`
/// meet. Every replacement keeps the length of the text.
String _fold(String text) {
  const from = 'İIçÇğĞıöÖşŞüÜ';
  const to = 'iicCgGioOsSuU';
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    final char = String.fromCharCode(rune);
    final at = from.indexOf(char);
    buffer.write(at < 0 ? char : to[at]);
  }
  return buffer.toString().toLowerCase();
}

String _collapse(String text) => text.replaceAll(RegExp(r'\s+'), ' ').trim();

(String, bool)? _readHeading(_Entry entry, List<ImportWarning> warnings) {
  var name = entry.body.replaceFirst(RegExp('^#+'), '').trim();
  var pool = false;
  name = name.replaceAllMapped(_tagPattern, (m) {
    if (!pool && _fold(m[1]!.trim()) == 'havuz') {
      pool = true;
      return '';
    }
    return m[0]!;
  });
  name = _collapse(name);
  if (name.isEmpty) {
    warnings.add(
      ImportWarning(entry.line, ImportWarningKind.emptyHeading, entry.body),
    );
    return null;
  }
  return (name, pool);
}

_TaskBuilder? _readTask(int line, String text, List<ImportWarning> warnings) {
  final fields = _TaskBuilder('', line);
  final seen = <String>{};
  final title = _collapse(
    text.replaceAllMapped(_tagPattern, (m) {
      final kind = _applyTag(m[1]!, fields, warnings, line, seen);
      return kind ? '' : m[0]!;
    }),
  );
  if (title.isEmpty) {
    warnings.add(ImportWarning(line, ImportWarningKind.emptyTitle, text));
    return null;
  }
  final task = _TaskBuilder(title, line)
    ..estimateMin = fields.estimateMin
    ..priority = fields.priority
    ..deadline = fields.deadline
    ..energy = fields.energy
    ..contexts = fields.contexts
    ..targetTotal = fields.targetTotal
    ..targetUnit = fields.targetUnit
    ..repeatable = fields.repeatable;
  return task;
}

/// Applies one `[tag]` to [task]; `false` leaves it in the text.
bool _applyTag(
  String inner,
  _TaskBuilder task,
  List<ImportWarning> warnings,
  int line,
  Set<String> seen,
) {
  final original = inner.trim();
  final folded = _fold(original);
  final tag = '[$inner]';

  bool claim(String kind) {
    if (seen.add(kind)) return true;
    warnings.add(ImportWarning(line, ImportWarningKind.duplicateTag, tag));
    return false;
  }

  void warn(ImportWarningKind kind) =>
      warnings.add(ImportWarning(line, kind, tag));

  if (folded == 'tekrar') {
    if (!claim('repeat')) return false;
    task.repeatable = true;
    return true;
  }

  final priority = RegExp(r'^!(yuksek|orta|dusuk|[1-4])$').firstMatch(folded);
  if (priority != null) {
    if (!claim('priority')) return false;
    task.priority = switch (priority[1]) {
      'yuksek' => 1,
      'orta' => 2,
      'dusuk' => 3,
      final n => int.parse(n!),
    };
    return true;
  }

  final deadline = RegExp(r'^son\s*:\s*(.*)$').firstMatch(folded);
  if (deadline != null) {
    final value = deadline[1]!.trim();
    try {
      final date = LogicalDate.parse(value);
      if (!claim('deadline')) return false;
      task.deadline = date;
      return true;
    } on FormatException {
      warn(ImportWarningKind.badDate);
      return false;
    }
  }

  final energy = RegExp(r'^enerji\s*:\s*(.*)$').firstMatch(folded);
  if (energy != null) {
    final value = switch (energy[1]!.trim()) {
      'dusuk' => ImportEnergy.low,
      'orta' => ImportEnergy.medium,
      'yuksek' => ImportEnergy.high,
      _ => null,
    };
    if (value == null) {
      warn(ImportWarningKind.unknownValue);
      return false;
    }
    if (!claim('energy')) return false;
    task.energy = value;
    return true;
  }

  final context = RegExp(r'^baglam\s*:\s*(.*)$').firstMatch(folded);
  if (context != null) {
    final contexts = <ImportContext>{};
    for (final part in context[1]!.split(RegExp('[,+]'))) {
      final value = switch (part.trim()) {
        'telefon' => ImportContext.phone,
        'bilgisayar' => ImportContext.computer,
        'ev' => ImportContext.home,
        'disari' => ImportContext.outside,
        _ => null,
      };
      if (value == null) {
        warn(ImportWarningKind.unknownValue);
        return false;
      }
      contexts.add(value);
    }
    if (!claim('context')) return false;
    task.contexts = contexts;
    return true;
  }

  final duration = _durationPattern.firstMatch(folded);
  if (duration != null &&
      folded.isNotEmpty &&
      (duration[1] != null || duration[2] != null)) {
    final hours = double.parse((duration[1] ?? '0').replaceFirst(',', '.'));
    final minutes = (hours * 60).round() + int.parse(duration[2] ?? '0');
    if (minutes < 1 || minutes > 24 * 60) {
      warn(ImportWarningKind.badDuration);
      return false;
    }
    if (!claim('duration')) return false;
    task.estimateMin = minutes;
    return true;
  }

  final target = _targetPattern.firstMatch(original);
  if (target != null) {
    final total = double.parse(target[1]!.replaceFirst(',', '.'));
    if (total <= 0) return false;
    if (!claim('target')) return false;
    task
      ..targetTotal = total
      ..targetUnit = target[2]!.trim();
    return true;
  }
  return false;
}

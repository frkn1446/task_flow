import 'package:flutter/widgets.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/engines/recurrence/recurrence_rule.dart';
import 'package:task_flow/features/jobs/domain/job_draft.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/presentation/routine_labels.dart';
import 'package:task_flow/features/tasks/domain/task.dart';

/// The state behind the add and edit page: what is typed and chosen so far.
class JobFields extends ChangeNotifier {
  /// An empty form.
  new({this._when = JobWhen.today, this._projectId});

  /// The form of [task]; [timeMin] is its time.
  new ofTask(Task task, {required LogicalDate today, int? timeMin})
    : _when = task.plannedDate == null
          ? JobWhen.later
          : task.plannedDate!.isAfter(today)
          ? JobWhen.onDate
          : JobWhen.today,
      _date = task.plannedDate,
      _minutes = task.estimateMin,
      _projectId = task.projectId {
    title.text = task.title;
    note.text = task.notes ?? '';
    time.text = timeMin == null ? '' : formatClock(timeMin);
  }

  /// The form of [routine].
  new ofRoutine(Routine routine)
    : _when = JobWhen.repeat,
      _days = daysOfRule(routine.rule) ?? allDays,
      _special = daysOfRule(routine.rule) == null ? routine.rule : null,
      _minutes = routine.estimateMin,
      _projectId = routine.projectId {
    title.text = routine.title;
    note.text = routine.notes ?? '';
    time.text = routine.timeMode == TimeMode.exact && routine.exactTime != null
        ? formatClock(routine.exactTime!)
        : '';
  }

  final title = TextEditingController();
  final time = TextEditingController();
  final note = TextEditingController();

  /// New steps, one per line.
  final steps = TextEditingController();

  JobWhen _when;
  LogicalDate? _date;
  Set<int> _days = allDays;
  RecurrenceRule? _special;
  int? _minutes;
  String? _projectId;
  bool _showErrors = false;

  JobWhen get when => _when;
  set when(JobWhen value) => _change(() => _when = value);

  /// The day of a task that is planned for another one.
  LogicalDate? get date => _date;

  /// Plans the task for [value]; `null` takes the day away.
  void plan(LogicalDate? value, {required LogicalDate today}) => _change(() {
    _date = value;
    _when = value == null
        ? JobWhen.later
        : value.isAfter(today)
        ? JobWhen.onDate
        : JobWhen.today;
  });

  Set<int> get days => _days;
  void toggleDay(int day) => _change(() {
    _days = _days.contains(day) ? _days.difference({day}) : {..._days, day};
  });

  /// A rule that does not go by weekdays; it wins over [days].
  RecurrenceRule? get special => _special;
  set special(RecurrenceRule? value) => setSpecial(value, valid: true);

  /// The special rule as it is being typed: without [valid] its number is
  /// unusable.
  void setSpecial(RecurrenceRule? value, {required bool valid}) => _change(() {
    _special = value;
    specialInvalid = !valid;
  });

  /// A special rule was chosen but its number is unusable.
  bool specialInvalid = false;

  int? get minutes => _minutes;
  set minutes(int? value) => _change(() => _minutes = value);

  String? get projectId => _projectId;
  set projectId(String? value) => _change(() => _projectId = value);

  /// Whether what is missing is pointed out: after the first try to save.
  bool get showErrors => _showErrors;

  bool get titleMissing => title.text.trim().isEmpty;
  bool get daysMissing =>
      _when == JobWhen.repeat && _special == null && _days.isEmpty;

  /// A task without a day has no time.
  bool get asksTime => _when != JobWhen.later;
  bool get timeInvalid =>
      asksTime && time.text.trim().isNotEmpty && parseClock(time.text) == null;

  bool get isValid =>
      !titleMissing &&
      !daysMissing &&
      !timeInvalid &&
      !(_when == JobWhen.repeat && specialInvalid);

  /// What to save, or `null` (and the errors show) while it is not complete.
  JobDraft? submit() {
    if (!isValid) {
      _change(() => _showErrors = true);
      return null;
    }
    return _draft();
  }

  /// What to save when the page is just left: nothing is pointed out any
  /// more, so an unusable name or time goes back to [title] and [timeMin].
  JobDraft leave({required String title, int? timeMin}) {
    if (titleMissing) this.title.text = title;
    if (timeInvalid) time.text = timeMin == null ? '' : formatClock(timeMin);
    if (daysMissing) _days = allDays;
    return _draft();
  }

  JobDraft _draft() {
    final text = note.text.trim();
    return JobDraft(
      // A pasted name may bring line breaks.
      title: title.text.trim().replaceAll(RegExp(r'\s*\n\s*'), ' '),
      when: _when,
      date: _date,
      rule: _special ?? ruleOfDays(_days),
      minutes: _minutes,
      timeMin: asksTime ? parseClock(time.text) : null,
      projectId: _projectId,
      steps: stepLines(steps.text),
      note: text.isEmpty ? null : text,
    );
  }

  /// Tells the page that a text changed, so its error can go.
  void typed() => _change(() {});

  void _change(VoidCallback change) {
    change();
    notifyListeners();
  }

  @override
  void dispose() {
    for (final c in [title, time, note, steps]) {
      c.dispose();
    }
    super.dispose();
  }
}

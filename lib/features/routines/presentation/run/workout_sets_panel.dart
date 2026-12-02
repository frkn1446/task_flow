import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine_step.dart';
import 'package:task_flow/features/routines/domain/workout_set_log.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/routines/presentation/run/run_clock.dart';
import 'package:task_flow/features/routines/presentation/run/workout_format.dart';
import 'package:task_flow/features/routines/presentation/run/workout_history_sheet.dart';
import 'package:task_flow/features/routines/presentation/run/workout_set_sheet.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The sets of one exercise in a workout run (ROADMAP 1.6.3, DESIGN §3.6):
/// a row per set with the target and last time's numbers in grey, a sheet to
/// enter what was done, and a rest countdown after each set (not after the
/// last one). Every entered set is saved at once (`workout_set_logs`).
class WorkoutSetsPanel extends ConsumerStatefulWidget {
  const new({
    required this.routineId,
    required this.step,
    required this.day,
    super.key,
  });

  final String routineId;
  final RoutineStep step;
  final LogicalDate day;

  @override
  ConsumerState<WorkoutSetsPanel> createState() => _WorkoutSetsPanelState();
}

class _WorkoutSetsPanelState extends ConsumerState<WorkoutSetsPanel> {
  List<WorkoutSetLog> _done = const [];
  List<WorkoutSetLog> _last = const [];
  late int _count = math.max(1, widget.step.sets ?? 1);
  int? _restLeft;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _guard(String what, Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error('routines', what, error: error, stackTrace: stack);
    }
  }

  Future<void> _load() => _guard('Loading the sets failed', () async {
    final repo = ref.read(workoutSetLogRepositoryProvider);
    final day = await repo.getDay(widget.routineId, widget.day);
    final done = [
      for (final set in day)
        if (set.stepId == widget.step.id) set,
    ];
    final last = await repo.lastTime(widget.step.id, before: widget.day);
    if (!mounted) return;
    setState(() {
      _done = done;
      _last = last;
      _count = math.max(
        _count,
        done.fold(0, (m, s) => math.max(m, s.setIndex)),
      );
    });
  });

  WorkoutSetLog? _doneAt(int index) =>
      _done.where((s) => s.setIndex == index).firstOrNull;

  WorkoutSetLog? _lastAt(int index) =>
      _last.where((s) => s.setIndex == index).firstOrNull;

  void _startRest() {
    final rest = widget.step.restSec;
    if (rest == null || rest <= 0) return;
    _timer?.cancel();
    setState(() => _restLeft = rest);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final left = _restLeft;
      if (left == null) return;
      setState(() => _restLeft = left - 1);
      if (left - 1 <= 0) _timer?.cancel();
    });
  }

  void _endRest() {
    _timer?.cancel();
    setState(() => _restLeft = null);
  }

  Future<void> _enter(int index) async {
    final done = _doneAt(index);
    final last = _lastAt(index);
    final step = widget.step;
    final entry = await showWorkoutSetSheet(
      context,
      number: index,
      initialReps: done?.reps ?? last?.reps ?? step.reps,
      initialWeight: done == null ? (last?.weight ?? step.weight) : done.weight,
      canRemove: done != null,
    );
    if (entry == null || !mounted) return;
    final repo = ref.read(workoutSetLogRepositoryProvider);
    await _guard('Saving a set failed', () async {
      if (entry.remove) {
        await repo.remove(done!.id);
      } else {
        await repo.record(
          routineId: widget.routineId,
          stepId: step.id,
          date: widget.day,
          setIndex: index,
          reps: entry.reps,
          weight: entry.weight,
        );
      }
      await _load();
    });
    if (!mounted) return;
    if (entry.remove) {
      _endRest();
    } else if (done == null && index < _count) {
      _startRest();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final step = widget.step;
    final target = l10n.workoutTargetLine(step);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          l10n.workoutSetsTitle,
          trailing: AppChip(
            l10n.workoutHistory,
            onTap: () => unawaited(
              showWorkoutHistorySheet(
                context,
                stepId: step.id,
                name: step.title,
              ),
            ),
          ),
        ),
        if (target.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.space.xs),
            child: Text(target, style: tokens.typography.meta),
          ),
        for (var i = 1; i <= _count; i++) _row(tokens, l10n, i),
        SizedBox(height: tokens.space.xxs),
        AppButton(
          label: l10n.workoutAddSet,
          kind: ButtonKind.soft,
          icon: AppIcons.add,
          onPressed: () => setState(() => _count++),
        ),
        if (_restLeft != null) ...[
          SizedBox(height: tokens.space.sm),
          _rest(tokens, l10n, _restLeft!),
        ],
      ],
    );
  }

  Widget _row(ThemeTokens tokens, AppLocalizations l10n, int index) {
    final done = _doneAt(index);
    final last = _lastAt(index);
    final hint = <String>[
      if (done == null && widget.step.reps != null)
        l10n.workoutTarget(
          l10n.workoutValue(widget.step.reps!, widget.step.weight),
        ),
      if (last != null)
        l10n.workoutLastTime(l10n.workoutValue(last.reps, last.weight)),
    ];
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.space.xs),
      child: Tappable(
        onTap: () => unawaited(_enter(index)),
        semanticLabel: l10n.workoutSetName(index),
        minSize: 1,
        child: Container(
          constraints: BoxConstraints(minHeight: tokens.space.minTouch),
          padding: EdgeInsets.symmetric(
            horizontal: tokens.space.sm,
            vertical: tokens.space.xs,
          ),
          decoration: BoxDecoration(
            color: tokens.colors.surfaceMuted,
            borderRadius: BorderRadius.circular(tokens.radii.control),
          ),
          child: Row(
            children: [
              if (done != null)
                Padding(
                  padding: EdgeInsets.only(right: tokens.space.xs),
                  child: AppIcon(AppIcons.check, color: tokens.colors.text),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.workoutSetName(index),
                      style: tokens.typography.body,
                    ),
                    for (final line in hint)
                      Text(line, style: tokens.typography.meta),
                  ],
                ),
              ),
              if (done != null)
                Text(
                  l10n.workoutValue(done.reps, done.weight),
                  style: tokens.typography.heading,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rest(ThemeTokens tokens, AppLocalizations l10n, int left) {
    final over = left <= 0;
    return Container(
      padding: EdgeInsets.all(tokens.space.sm),
      decoration: BoxDecoration(
        color: tokens.colors.surfaceMuted,
        borderRadius: BorderRadius.circular(tokens.radii.control),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              over ? l10n.workoutRestOver : l10n.workoutRestRunning,
              style: tokens.typography.heading,
            ),
          ),
          if (!over)
            Padding(
              padding: EdgeInsets.only(right: tokens.space.sm),
              child: Text(
                formatRunClock(left),
                style: tokens.typography.display,
              ),
            ),
          AppButton(
            label: over ? l10n.runClose : l10n.workoutRestSkip,
            kind: ButtonKind.soft,
            onPressed: _endRest,
          ),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/recurrence/recurrence.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_log.dart';
import 'package:task_flow/features/routines/domain/routine_run.dart';
import 'package:task_flow/features/routines/domain/routine_step.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/routines/presentation/run/run_closed_view.dart';
import 'package:task_flow/features/routines/presentation/run/run_menu.dart';
import 'package:task_flow/features/routines/presentation/run/run_providers.dart';
import 'package:task_flow/features/routines/presentation/run/run_sheets.dart';
import 'package:task_flow/features/routines/presentation/run/run_step_view.dart';
import 'package:task_flow/features/routines/presentation/run/workout_sets_panel.dart';
import 'package:task_flow/features/timer/domain/timer_record.dart';
import 'package:task_flow/features/timer/presentation/timer_actions.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The page of a chain or workout while it is done (ROADMAP 1.5.5, DESIGN
/// §3.6): the current step big with its picture and a countdown, the next
/// step, and Tamam, Duraklat/Devam and Atla; the rest is in the ⋯ menu
/// (DNT-36).
///
/// The routine runs on ONE timer session (DNT-34 B5): the time of the step
/// is what that session worked since the step began, read from the stored
/// timestamps. Nothing counts in memory, so leaving the screen, a killed app
/// or a reboot changes nothing. With `advance_mode = auto` the next step
/// starts when the time runs out, and a run left alone catches up.
class RoutineRunScreen extends ConsumerStatefulWidget {
  const new({required this.routineId, super.key});

  final String routineId;

  @override
  ConsumerState<RoutineRunScreen> createState() => _RoutineRunScreenState();
}

class _RoutineRunScreenState extends ConsumerState<RoutineRunScreen> {
  /// The day this run belongs to: that of the open session (last night's
  /// goes on after midnight), else today. Known once [_findDay] is through.
  LogicalDate? _day;

  /// A progress the clock has reached and that is being saved.
  StepProgress? _catchingUp;

  /// The sets of each exercise, reached by "Set ekle" in the menu.
  final _sets = <String, GlobalKey<WorkoutSetsPanelState>>{};

  @override
  void initState() {
    super.initState();
    unawaited(_findDay());
  }

  Future<T?> _guard<T>(String what, Future<T?> Function() action) async {
    try {
      return await action();
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error('routines', what, error: error, stackTrace: stack);
      return null;
    }
  }

  Future<void> _findDay() async {
    final open = await _guard(
      'Opening the run failed',
      () => ref
          .read(timerRepositoryProvider)
          .openFor(TimerTargetType.routine, widget.routineId),
    );
    if (!mounted) return;
    setState(() => _day = open?.date ?? ref.read(todayProvider));
  }

  /// Stores [next]; the last step finishes the routine.
  Future<void> _save(
    Routine routine,
    List<RoutineStep> steps,
    StepProgress next, {
    int overrunMs = 0,
  }) async {
    final day = _day!;
    final run = buildRunSteps(steps, next, weekday: day.weekday);
    final finished = isRunFinished(run, next);
    final change = await _guard(
      'Saving the run failed',
      () => ref
          .read(workServiceProvider)
          .saveRun(
            routine.id,
            day,
            next,
            finished: finished,
            overrunMs: overrunMs,
          ),
    );
    if (change == null || !mounted) return;
    unawaited(
      ref
          .read(undoSnackbarServiceProvider)
          .show(
            AppLocalizations.of(context).routineMarkedDone(routine.title),
            onUndo: () => _guard<void>('Undoing failed', change.undo),
          ),
    );
  }

  /// Saves the steps whose time ran out by themselves.
  void _catchUp(
    Routine routine,
    List<RoutineStep> steps,
    StepProgress reached,
    int workedMs,
  ) {
    if (_catchingUp?.markMs == reached.markMs) return;
    _catchingUp = reached;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        _save(
          routine,
          steps,
          reached,
          overrunMs: stepElapsedMs(reached, workedMs),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final day = _day;
    final routineValue = ref.watch(routineByIdProvider(widget.routineId));
    final stepsValue = ref.watch(routineStepsProvider(widget.routineId));
    final routine = routineValue.value;
    final steps = stepsValue.value;

    Widget body = const SizedBox.shrink();
    String? position;
    VoidCallback? menu;
    if (routineValue.hasValue && !(routine?.kind.hasSteps ?? false)) {
      body = EmptyState(title: l10n.routineNotFound);
    } else if (routine != null && steps != null && day != null) {
      final progress = ref.watch(
        routineRunProgressProvider(widget.routineId, day),
      );
      final log = ref.watch(routineLogOnProvider(widget.routineId, day));
      if (progress.hasValue && log.hasValue) {
        final outcome = log.value?.outcome;
        if (outcome != null && outcome != RoutineOutcome.missed) {
          body = RunClosedView(routine: routine, day: day, outcome: outcome);
        } else {
          (body, position, menu) = _openView(
            routine,
            steps,
            progress.value!,
            day,
          );
        }
      }
    }
    return Scaffold(
      backgroundColor: tokens.colors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.space.xs,
                tokens.space.xs,
                tokens.space.pageGutter,
                tokens.space.xs,
              ),
              child: Row(
                children: [
                  Tappable(
                    onTap: context.closeScreen,
                    semanticLabel: l10n.runClose,
                    child: AppIcon(AppIcons.close, color: tokens.colors.text),
                  ),
                  Expanded(
                    child: Text(
                      routine?.title ?? '',
                      style: tokens.typography.heading,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (position != null) ...[
                    SizedBox(width: tokens.space.xs),
                    Text(position, style: tokens.typography.meta),
                  ],
                  if (menu != null) ...[
                    SizedBox(width: tokens.space.xs),
                    AppIconButton(
                      icon: AppIcons.more,
                      onPressed: menu,
                      semanticLabel: l10n.runMenu,
                      size: 40,
                      style: IconButtonStyle.soft,
                    ),
                  ],
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }

  /// The page while the routine is open, "3/6" and what ⋯ opens.
  (Widget, String?, VoidCallback) _openView(
    Routine routine,
    List<RoutineStep> steps,
    StepProgress stored,
    LogicalDate day,
  ) {
    final l10n = AppLocalizations.of(context);
    final sessions = [
      for (final r
          in ref.watch(daySessionsProvider(day)).value ?? const <TimerRecord>[])
        if (r.targetType == TimerTargetType.routine &&
            r.targetId == widget.routineId)
          r,
    ];
    final open = sessions.where((r) => r.isOpen).firstOrNull;
    // Only a running session needs the second hand.
    final now = open != null && open.isRunning
        ? ref.watch(timerNowProvider).value ?? 0
        : 0;
    final worked = sessions.fold<int>(
      0,
      (sum, r) => sum + elapsedMs(r.session, now),
    );
    final run = buildRunSteps(steps, stored, weekday: day.weekday);
    var progress = stored;
    if (routine.advanceMode == AdvanceMode.auto && now > 0) {
      progress = advanceRun(run, stored, workedMs: worked);
      if (progress.done.length > stored.done.length) {
        _catchUp(routine, steps, progress, worked);
      }
    }
    final remaining = remainingSteps(run, progress);
    final running = open?.isRunning ?? false;
    final toggle = AppButton(
      label: open == null
          ? l10n.actionStart
          : running
          ? l10n.actionPause
          : l10n.actionResume,
      icon: running ? AppIcons.pause : AppIcons.play,
      kind: ButtonKind.soft,
      expand: true,
      onPressed: () => unawaited(
        open == null
            ? ref
                  .read(timerActionsProvider)
                  .start(
                    context,
                    TimerTargetType.routine,
                    targetId: widget.routineId,
                  )
            : ref.read(timerServiceProvider).toggle(open.id),
      ),
    );
    final step = remaining.firstOrNull;
    final exercise = routine.kind == RoutineKind.workout
        ? steps.where((s) => s.id == step?.id).firstOrNull
        : null;
    final sets = exercise == null
        ? null
        : _sets[exercise.id] ??= GlobalKey<WorkoutSetsPanelState>();
    void menu() => unawaited(
      showRunMenu(
        context,
        ref,
        routine: routine,
        day: day,
        open: open,
        started: !stored.isEmpty,
        exercise: exercise,
        onAddSet: () => sets?.currentState?.addSet(),
        onDuration: step == null
            ? null
            : () => unawaited(_changeDuration(routine, steps, step)),
        onExtra: () => unawaited(_addExtra(routine, steps)),
      ),
    );
    if (step == null) {
      return (
        EmptyState(
          title: routine.title,
          message: run.isEmpty ? l10n.runNoStepsToday : l10n.runAllStepsDone,
          action: run.isEmpty
              ? AppButton(label: l10n.runClose, onPressed: context.closeScreen)
              : AppButton(
                  label: l10n.runMenuFinish,
                  icon: AppIcons.check,
                  onPressed: () => unawaited(
                    open == null
                        ? _save(routine, steps, progress)
                        : ref.read(timerActionsProvider).finish(context, open),
                  ),
                ),
        ),
        null,
        menu,
      );
    }
    final at = runPosition(run, step);
    return (
      RunStepView(
        step: step,
        next: remaining.length > 1 ? remaining[1] : null,
        elapsedSec: stepElapsedMs(progress, worked) ~/ 1000,
        workoutStep: exercise,
        setsKey: sets,
        routineId: widget.routineId,
        day: day,
        toggle: toggle,
        onDone: () => unawaited(
          _save(routine, steps, withDone(progress, step.id, workedMs: worked)),
        ),
        onSkip: () => unawaited(
          _save(
            routine,
            steps,
            withSkipped(progress, step.id, workedMs: worked),
          ),
        ),
      ),
      l10n.runPosition(at.position, at.total),
      menu,
    );
  }

  /// The progress as stored now: a sheet was open in the meantime.
  StepProgress get _stored =>
      ref.read(routineRunProgressProvider(widget.routineId, _day!)).value ??
      StepProgress.empty;

  Future<void> _changeDuration(
    Routine routine,
    List<RoutineStep> steps,
    RunStep step,
  ) async {
    final seconds = await showRunDurationSheet(
      context,
      currentSec: step.durationSec,
    );
    if (seconds == null || !mounted) return;
    await _save(routine, steps, withDuration(_stored, step.id, seconds));
  }

  Future<void> _addExtra(Routine routine, List<RoutineStep> steps) async {
    final extra = await showRunExtraSheet(context);
    if (extra == null || !mounted) return;
    final progress = _stored;
    final used = {for (final e in progress.extras) e.id};
    var n = used.length;
    while (used.contains('extra-$n')) {
      n++;
    }
    await _save(
      routine,
      steps,
      withExtra(
        progress,
        ExtraStep(
          id: 'extra-$n',
          title: extra.title,
          durationSec: extra.durationSec,
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/db/db_providers.dart';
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
import 'package:task_flow/features/routines/presentation/run/run_clock.dart';
import 'package:task_flow/features/routines/presentation/run/run_providers.dart';
import 'package:task_flow/features/routines/presentation/run/run_sheets.dart';
import 'package:task_flow/features/routines/presentation/run/workout_sets_panel.dart';
import 'package:task_flow/features/timer/presentation/timer_actions.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Where the unfinished run of a routine on a day is kept (per device).
String routineRunKey(String routineId, LogicalDate day) =>
    'routine_run:$routineId:${day.toIso()}';

/// The executor of a chain or workout (ROADMAP 1.5.5, DESIGN §3.6): the
/// current step big with its picture and a countdown, the next step, and
/// Tamam / Atla / Süre değiştir / Adım ekle. With `advance_mode = auto` the
/// next step starts when the time runs out. The run survives leaving the
/// screen; finishing records the day as done with the step progress.
class RoutineRunScreen extends ConsumerStatefulWidget {
  const new({required this.routineId, super.key});

  final String routineId;

  @override
  ConsumerState<RoutineRunScreen> createState() => _RoutineRunScreenState();
}

class _RoutineRunScreenState extends ConsumerState<RoutineRunScreen> {
  Routine? _routine;
  List<RoutineStep> _steps = const [];
  StepProgress _progress = StepProgress.empty;
  late LogicalDate _day;
  bool _missing = false;
  bool _finished = false;
  int _elapsed = 0;
  String? _currentId;
  Timer? _timer;
  int _extraCounter = 0;

  @override
  void initState() {
    super.initState();
    _day = ref.read(todayProvider);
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

  Future<void> _load() => _guard('Opening the run failed', () async {
    final repo = ref.read(routineRepositoryProvider);
    final routine = await repo.get(widget.routineId);
    if (routine == null || !routine.kind.hasSteps) {
      if (mounted) setState(() => _missing = true);
      return;
    }
    final steps = await repo.getSteps(widget.routineId);
    final store = ref.read(uiStateStoreProvider);
    final saved = await store.get(routineRunKey(routine.id, _day));
    final log = await ref
        .read(routineLogRepositoryProvider)
        .get(routine.id, _day);
    if (!mounted) return;
    setState(() {
      _routine = routine;
      _steps = steps;
      _progress = StepProgress.parse(saved);
      _finished = log?.outcome == RoutineOutcome.done;
      if (_finished && log != null) _progress = log.progress;
    });
    _syncTimer();
  });

  List<RunStep> get _run =>
      buildRunSteps(_steps, _progress, weekday: _day.weekday);

  RunStep? get _current => remainingSteps(_run, _progress).firstOrNull;

  /// Starts the countdown of a new current step, or stops it.
  void _syncTimer() {
    final current = _finished ? null : _current;
    if (current?.id == _currentId && _timer != null) return;
    _currentId = current?.id;
    _elapsed = 0;
    _timer?.cancel();
    _timer = null;
    if (current == null) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    final current = _current;
    if (current == null) return;
    setState(() => _elapsed++);
    final length = current.durationSec;
    if (_routine?.advanceMode == AdvanceMode.auto &&
        length != null &&
        _elapsed >= length) {
      unawaited(_complete(current));
    }
  }

  Future<void> _persist() => ref
      .read(uiStateStoreProvider)
      .set(routineRunKey(widget.routineId, _day), _progress.encode());

  Future<void> _apply(StepProgress next) async {
    setState(() => _progress = next);
    _syncTimer();
    await _guard('Saving the run failed', _persist);
    if (!_finished && isRunFinished(_run, _progress)) await _finish();
  }

  Future<void> _complete(RunStep step) => _apply(withDone(_progress, step.id));

  Future<void> _skip(RunStep step) => _apply(withSkipped(_progress, step.id));

  Future<void> _finish() => _guard('Finishing the run failed', () async {
    await ref
        .read(routineLogRepositoryProvider)
        .setOutcome(
          widget.routineId,
          _day,
          RoutineOutcome.done,
          progress: _progress,
        );
    await ref
        .read(uiStateStoreProvider)
        .set(routineRunKey(widget.routineId, _day), null);
    if (!mounted) return;
    setState(() => _finished = true);
    _syncTimer();
  });

  Future<void> _changeDuration(RunStep step) async {
    final seconds = await showRunDurationSheet(
      context,
      currentSec: step.durationSec,
    );
    if (seconds == null || !mounted) return;
    await _apply(withDuration(_progress, step.id, seconds));
  }

  Future<void> _addExtra() async {
    final extra = await showRunExtraSheet(context);
    if (extra == null || !mounted) return;
    _extraCounter++;
    await _apply(
      withExtra(
        _progress,
        ExtraStep(
          id: 'extra-${_progress.extras.length}-$_extraCounter',
          title: extra.title,
          durationSec: extra.durationSec,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final routine = _routine;
    final Widget body;
    if (_missing) {
      body = EmptyState(title: l10n.routineNotFound);
    } else if (routine == null) {
      body = const SizedBox.shrink();
    } else if (_finished) {
      body = _finishedView(context, routine);
    } else if (_current == null) {
      body = EmptyState(
        title: routine.title,
        message: l10n.runNoStepsToday,
        action: AppButton(label: l10n.runClose, onPressed: context.closeScreen),
      );
    } else {
      body = _stepView(context, _current!);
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
                    ),
                  ),
                  if (routine != null && !_finished && _current != null)
                    Text(() {
                      final p = runPosition(_run, _current!);
                      return l10n.runPosition(p.position, p.total);
                    }(), style: tokens.typography.meta),
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }

  Widget _finishedView(BuildContext context, Routine routine) {
    final l10n = AppLocalizations.of(context);
    return EmptyState(
      title: l10n.runFinishedTitle,
      message: l10n.runFinishedMessage(routine.title),
      action: AppButton(
        label: l10n.runClose,
        icon: AppIcons.check,
        onPressed: context.closeScreen,
      ),
    );
  }

  Widget _stepView(BuildContext context, RunStep step) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final remaining = remainingSteps(_run, _progress);
    final next = remaining.length > 1 ? remaining[1] : null;
    final length = step.durationSec;
    final left = length == null ? null : length - _elapsed;
    final image = ref.watch(stepImageProvider(step.id)).value;
    final workoutStep = _routine?.kind == RoutineKind.workout && !step.isExtra
        ? _steps.where((s) => s.id == step.id).firstOrNull
        : null;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        tokens.space.pageGutter,
        tokens.space.md,
        tokens.space.pageGutter,
        tokens.space.xxl,
      ),
      children: [
        if (step.isExtra)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.space.xs),
            child: Align(
              alignment: Alignment.centerLeft,
              child: AppChip(l10n.runExtraBadge, tonalIndex: 2),
            ),
          ),
        Text(step.title, style: tokens.typography.display),
        SizedBox(height: tokens.space.md),
        if (image != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(tokens.radii.control),
            child: Image.file(
              image,
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        if (image != null) SizedBox(height: tokens.space.md),
        // An exercise without a time limit shows its sets instead of a ring.
        if (workoutStep == null || length != null) ...[
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                TimerRing(
                  progress: length == null || length == 0
                      ? 0
                      : _elapsed / length,
                  size: 200,
                  strokeWidth: 10,
                ),
                Semantics(
                  label: left == null ? l10n.runNoLimit : formatRunClock(left),
                  child: Text(
                    left == null ? '—' : formatRunClock(left),
                    style: tokens.typography.display,
                  ),
                ),
              ],
            ),
          ),
          if (length == null)
            Padding(
              padding: EdgeInsets.only(top: tokens.space.xs),
              child: Center(
                child: Text(l10n.runNoLimit, style: tokens.typography.meta),
              ),
            ),
        ],
        if (workoutStep != null) ...[
          SizedBox(height: tokens.space.md),
          WorkoutSetsPanel(
            key: ValueKey(workoutStep.id),
            routineId: widget.routineId,
            step: workoutStep,
            day: _day,
          ),
        ],
        SizedBox(height: tokens.space.md),
        Text(
          next == null ? l10n.runLastStep : l10n.runNext(next.title),
          style: tokens.typography.meta,
        ),
        SizedBox(height: tokens.space.lg),
        AppButton(
          label: l10n.runDone,
          icon: AppIcons.check,
          expand: true,
          onPressed: () => unawaited(_complete(step)),
        ),
        SizedBox(height: tokens.space.sm),
        Wrap(
          spacing: tokens.space.xs,
          runSpacing: tokens.space.xs,
          children: [
            AppButton(
              label: l10n.runSkip,
              kind: ButtonKind.soft,
              onPressed: () => unawaited(_skip(step)),
            ),
            AppButton(
              label: l10n.runChangeDuration,
              kind: ButtonKind.soft,
              onPressed: () => unawaited(_changeDuration(step)),
            ),
            if (!step.isExtra)
              AppButton(
                label: l10n.runStartTimer,
                kind: ButtonKind.soft,
                icon: AppIcons.play,
                onPressed: () => unawaited(
                  ref
                      .read(timerActionsProvider)
                      .startOrToggle(
                        context,
                        TimerTargetType.routineStep,
                        step.id,
                      ),
                ),
              ),
            AppButton(
              label: l10n.runAddStep,
              kind: ButtonKind.soft,
              icon: AppIcons.add,
              onPressed: () => unawaited(_addExtra()),
            ),
          ],
        ),
      ],
    );
  }
}

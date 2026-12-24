import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/calendar/presentation/calendar_providers.dart';
import 'package:task_flow/features/jobs/domain/job_draft.dart';
import 'package:task_flow/features/jobs/presentation/job_fields.dart';
import 'package:task_flow/features/jobs/presentation/job_form.dart';
import 'package:task_flow/features/jobs/presentation/job_form_parts.dart';
import 'package:task_flow/features/jobs/presentation/job_providers.dart';
import 'package:task_flow/features/jobs/presentation/job_saver.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/detail/task_advanced.dart';
import 'package:task_flow/features/tasks/presentation/detail/task_field_cards.dart';
import 'package:task_flow/features/tasks/presentation/task_actions.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_sheets.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The edit page of a task (DNT-34 E4): the add form filled in, and the
/// other fields under "Gelişmiş". "Kaydet" saves and closes; leaving the
/// page saves as well, so nothing typed is lost. The fields under
/// "Gelişmiş" are saved at once.
class TaskDetailScreen extends ConsumerStatefulWidget {
  const new({required this.taskId, this.openChecklist = false, super.key});

  final String taskId;

  /// Opens the page at its steps ("alt adımlara böl").
  final bool openChecklist;

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  final _url = TextEditingController();
  final _emoji = TextEditingController();

  /// What the closing page needs: `ref` is off limits by then.
  late final JobSaver _saver;
  late final TaskRepository _repo;
  late final AppLogger _logger;
  late AppLocalizations _l10n;
  late LogicalDate _today;
  late AdvanceMode _advance;

  JobFields? _fields;

  /// The task and its form as they were.
  late Task _before;
  late JobDraft _draft;
  int? _time;
  bool _missing = false;
  bool _advanced = false;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(taskRepositoryProvider);
    _logger = ref.read(appLoggerProvider);
    _saver = JobSaver(
      service: ref.read(jobFormServiceProvider),
      undo: ref.read(undoSnackbarServiceProvider),
      logger: _logger,
    );
    unawaited(_load());
  }

  @override
  void dispose() {
    _leave();
    _url.dispose();
    _emoji.dispose();
    _fields?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final task = await _repo.get(widget.taskId);
    final time = task == null || !mounted
        ? null
        : await ref
              .read(reminderRepositoryProvider)
              .timeOfTask(task.id, task.plannedDate);
    if (!mounted) return;
    setState(() {
      if (task == null) {
        _missing = true;
        return;
      }
      _before = task;
      _time = time;
      _url.text = task.url ?? '';
      _emoji.text = task.emoji ?? '';
      final fields = _fields = JobFields.ofTask(
        task,
        today: ref.read(todayProvider),
        timeMin: time,
      );
      _draft = fields.leave(title: task.title);
    });
  }

  Future<void> _edit(Task Function(Task task) change) async {
    try {
      await _repo.edit(widget.taskId, change);
    } on Object catch (error, stack) {
      _logger.error(
        'tasks',
        'Saving task ${widget.taskId} failed',
        error: error,
        stackTrace: stack,
      );
    }
  }

  void _store(JobDraft draft) {
    final url = _url.text.trim();
    final emoji = _emoji.text.trim();
    // Only what was typed here: the cards save the rest themselves.
    if (url != (_before.url ?? '') || emoji != (_before.emoji ?? '')) {
      unawaited(_edit((t) => t.copyWith(url: url, emoji: emoji)));
    }
    if (draft.sameAs(_draft)) {
      _saver.done = true;
      return;
    }
    final (today, advance) = (_today, _advance);
    unawaited(
      _saver.save(
        what: 'task ${widget.taskId}',
        message: _l10n.jobNowRepeats(draft.title),
        action: (service) => service.saveTask(
          widget.taskId,
          draft,
          today: today,
          advance: advance,
        ),
      ),
    );
  }

  void _save() {
    final draft = _fields?.submit();
    if (draft == null) return;
    _store(draft);
    context.closeScreen();
  }

  /// Keeps what was typed when the page is left without "Kaydet".
  void _leave() {
    final fields = _fields;
    if (fields == null || _saver.done) return;
    _store(fields.leave(title: _before.title, timeMin: _time));
  }

  /// Runs [action] on the saved task and closes the page.
  void _act(Task task, Future<void> Function(TaskActions actions) action) {
    final actions = ref.read(taskActionsProvider);
    _leave();
    unawaited(action(actions));
    context.closeScreen();
  }

  Future<void> _menu(Task task) async {
    final l10n = _l10n;
    await showRowMenu(
      context,
      title: task.title,
      items: [
        if (task.isDone)
          (
            label: l10n.actionReopen,
            onTap: () => _act(task, (a) => a.reopen(task)),
            destructive: false,
          )
        else
          (
            label: l10n.actionComplete,
            onTap: () => _act(task, (a) => a.complete(task, l10n)),
            destructive: false,
          ),
        if (task.isOpen)
          (
            label: l10n.taskActionWait,
            onTap: () => unawaited(
              ref.read(taskActionsProvider).setWaiting(task, waiting: true),
            ),
            destructive: false,
          ),
        if (task.isWaiting)
          (
            label: l10n.taskActionResume,
            onTap: () => unawaited(
              ref.read(taskActionsProvider).setWaiting(task, waiting: false),
            ),
            destructive: false,
          ),
        if (!task.isDone)
          (
            label: l10n.taskActionPostpone,
            onTap: () => unawaited(_postpone(task)),
            destructive: false,
          ),
        (
          label: l10n.taskActionDelete,
          onTap: () => _act(task, (a) => a.delete([task], l10n)),
          destructive: true,
        ),
      ],
    );
  }

  Future<void> _postpone(Task task) async {
    final date = await showPostponeSheet(context, today: _today);
    if (date == null || !mounted) return;
    _act(task, (a) => a.postpone(task, date, _l10n));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = _l10n = AppLocalizations.of(context);
    _today = ref.watch(todayProvider);
    _advance = AdvanceMode.fromStorage(
      ref.watch(settingProvider(AppSettings.defaultAdvance)),
    );
    final fields = _fields;
    final async = ref.watch(taskByIdProvider(widget.taskId));
    final task = async.value;
    final ready = fields != null && task != null;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _leave();
      },
      child: JobEditFrame(
        onBack: context.closeScreen,
        onMenu: ready ? () => unawaited(_menu(task)) : null,
        onSave: _save,
        empty: ready
            ? null
            : _missing || (fields != null && !async.isLoading)
            ? EmptyState(title: l10n.taskNotFound)
            : const SizedBox.shrink(),
        children: !ready
            ? const []
            : [
                ListenableBuilder(
                  listenable: fields,
                  builder: (context, _) => _form(context, l10n, task, fields),
                ),
              ],
      ),
    );
  }

  Widget _form(
    BuildContext context,
    AppLocalizations l10n,
    Task task,
    JobFields fields,
  ) {
    final tokens = context.tokens;
    final steps = ref.watch(checklistOfProvider(widget.taskId)).value ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (task.isWaiting)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.space.xs),
            child: Text(
              l10n.taskStatusWaiting,
              style: tokens.typography.caption,
            ),
          ),
        JobForm(
          fields: fields,
          detailsOpen: widget.openChecklist,
          focusSteps: widget.openChecklist,
          stepCount: steps.length,
          stepsEditor: steps.isEmpty
              ? null
              : ChecklistCard(taskId: task.id, onClear: _clearSteps),
        ),
        // A task that starts to repeat becomes a routine: these no longer
        // apply.
        if (fields.when != JobWhen.repeat) ...[
          FoldHeader(
            key: const ValueKey('job-advanced'),
            title: l10n.jobAdvanced,
            open: _advanced,
            onTap: () => setState(() => _advanced = !_advanced),
            summary: taskAdvancedSummary(
              l10n,
              task,
              filledTaskFields(ref, task),
              hasRecords:
                  ref
                      .watch(
                        targetSessionsProvider(TimerTargetType.task, task.id),
                      )
                      .value
                      ?.isNotEmpty ??
                  false,
            ),
          ),
          if (_advanced)
            TaskAdvanced(
              task: task,
              fields: fields,
              url: _url,
              emoji: _emoji,
              onEdit: _edit,
            ),
        ],
      ],
    );
  }

  Future<void> _clearSteps() async {
    final repo = ref.read(checklistRepositoryProvider);
    for (final item in await repo.getAll(widget.taskId)) {
      await repo.delete(item.id);
    }
  }
}

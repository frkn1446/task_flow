import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/format/duration_format.dart';
import 'package:task_flow/core/format/minutes.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/tasks/data/task_repository.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';
import 'package:task_flow/features/tasks/presentation/detail/task_field_cards.dart';
import 'package:task_flow/features/tasks/presentation/detail/task_target_card.dart';
import 'package:task_flow/features/tasks/presentation/task_actions.dart';
import 'package:task_flow/features/tasks/presentation/task_list_settings.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_sheets.dart';
import 'package:task_flow/features/timer/presentation/time_records_card.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The page of one task (DESIGN §3.9, ROADMAP 1.2.4): a title and a row of
/// "Alan ekle" chips; only the fields that have a value (or were just
/// added) show as cards. Every change is saved at once; text is saved when
/// the field is left, submitted, or the page closes.
class TaskDetailScreen extends ConsumerStatefulWidget {
  const new({required this.taskId, this.openChecklist = false, super.key});

  final String taskId;

  /// Opens the page with the sub-steps card shown ("alt adımlara böl").
  final bool openChecklist;

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  final _title = TextEditingController();
  final _notes = TextEditingController();
  final _url = TextEditingController();
  final _emoji = TextEditingController();
  final _titleFocus = FocusNode();
  final _notesFocus = FocusNode();
  final _urlFocus = FocusNode();
  final _emojiFocus = FocusNode();

  /// Fields the user added in this visit but that are still empty.
  late final _opened = <TaskField>{
    if (widget.openChecklist) TaskField.checklist,
  };
  bool _loaded = false;
  bool _titleMissing = false;

  /// What dispose needs: `ref` is off limits once the page is closing.
  late final TaskRepository _repo;
  late final AppLogger _logger;
  Task? _current;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(taskRepositoryProvider);
    _logger = ref.read(appLoggerProvider);
    for (final focus in [_titleFocus, _notesFocus, _urlFocus, _emojiFocus]) {
      focus.addListener(() {
        if (!focus.hasFocus) unawaited(_commitTexts());
      });
    }
  }

  @override
  void dispose() {
    _closing = true;
    unawaited(_commitTexts());
    for (final c in [_title, _notes, _url, _emoji]) {
      c.dispose();
    }
    for (final f in [_titleFocus, _notesFocus, _urlFocus, _emojiFocus]) {
      f.dispose();
    }
    super.dispose();
  }

  Task? get _task => _current;

  void _loadTexts(Task task) {
    _title.text = task.title;
    _notes.text = task.notes ?? '';
    _url.text = task.url ?? '';
    _emoji.text = task.emoji ?? '';
    _loaded = true;
  }

  /// [task] with the texts as typed; a blank title keeps the old one.
  Task _withTexts(Task task) => task.copyWith(
    title: _title.text.trim().isEmpty ? task.title : _title.text.trim(),
    notes: _notes.text,
    url: _url.text,
    emoji: _emoji.text,
  );

  Future<void> _save(Task Function(Task task) change) async {
    final task = _task;
    if (task == null) return;
    try {
      await _repo.update(change(_withTexts(task)));
    } on Object catch (error, stack) {
      _logger.error(
        'tasks',
        'Saving task ${widget.taskId} failed',
        error: error,
        stackTrace: stack,
      );
    }
  }

  Future<void> _commitTexts() async {
    if (!_loaded) return;
    final task = _task;
    if (task == null) return;
    final blank = _title.text.trim().isEmpty;
    if (!_closing && mounted && blank != _titleMissing) {
      setState(() => _titleMissing = blank);
    }
    final typed = _withTexts(task);
    final changed =
        typed.title != task.title ||
        (typed.notes ?? '') != (task.notes ?? '') ||
        (typed.url ?? '') != (task.url ?? '') ||
        (typed.emoji ?? '') != (task.emoji ?? '');
    if (changed) await _save((t) => t);
  }

  bool _filled(TaskField field, Task task, {required bool hasSteps}) =>
      switch (field) {
        TaskField.duration => task.estimateMin != null,
        TaskField.notes => (task.notes ?? '').isNotEmpty,
        TaskField.checklist => hasSteps,
        TaskField.priority => task.priority != null,
        TaskField.deadline => task.deadline != null,
        TaskField.planned => task.plannedDate != null,
        TaskField.tags => false,
        TaskField.energy => task.energy != null,
        TaskField.context => task.contextMask != null,
        TaskField.appearance => task.color != null || task.emoji != null,
        TaskField.url => (task.url ?? '').isNotEmpty,
        TaskField.attachments => false,
        TaskField.target => task.targetTotal != null,
        TaskField.devices =>
          task.localOnly || task.visibleOn != DeviceVisibility.allDevices,
      };

  /// The chip of [field] was pressed: pickers open at once, the others show
  /// their card.
  Future<void> _addField(TaskField field) async {
    switch (field) {
      case TaskField.duration:
        await _pickDuration();
      case TaskField.deadline:
        await _pickDate(deadline: true);
      case TaskField.planned:
        await _pickDate(deadline: false);
      case TaskField.priority:
        setState(() => _opened.add(field));
        await _save((t) => t.copyWith(priority: 2));
      case TaskField.notes ||
          TaskField.checklist ||
          TaskField.tags ||
          TaskField.energy ||
          TaskField.context ||
          TaskField.appearance ||
          TaskField.url ||
          TaskField.attachments ||
          TaskField.target ||
          TaskField.devices:
        setState(() => _opened.add(field));
    }
  }

  Future<void> _pickDuration() async {
    final choice = await showDurationSheet(
      context,
      current: _task?.estimateMin,
    );
    if (choice == null) return;
    await _save((t) => t.copyWith(estimateMin: choice.value));
  }

  Future<void> _pickDate({required bool deadline}) async {
    final task = _task;
    if (task == null) return;
    final result = await showAppDatePicker(
      context,
      today: ref.read(todayProvider),
      initial: deadline ? task.deadline : task.plannedDate,
    );
    if (result == null) return;
    await _save(
      (t) => deadline
          ? t.copyWith(deadline: result.date)
          : t.copyWith(plannedDate: result.date),
    );
  }

  /// Hides the card of [field] and empties it.
  Future<void> _clear(TaskField field) async {
    setState(() => _opened.remove(field));
    switch (field) {
      case TaskField.duration:
        await _save((t) => t.copyWith(estimateMin: null));
      case TaskField.notes:
        _notes.clear();
        await _save((t) => t.copyWith(notes: null));
      case TaskField.checklist:
        final repo = ref.read(checklistRepositoryProvider);
        for (final item in await repo.getAll(widget.taskId)) {
          await repo.delete(item.id);
        }
      case TaskField.priority:
        await _save((t) => t.copyWith(priority: null));
      case TaskField.deadline:
        await _save((t) => t.copyWith(deadline: null));
      case TaskField.planned:
        await _save((t) => t.copyWith(plannedDate: null));
      case TaskField.tags:
        await ref
            .read(tagRepositoryProvider)
            .setTaskTags(widget.taskId, <String>{});
      case TaskField.energy:
        await _save((t) => t.copyWith(energy: null));
      case TaskField.context:
        await _save((t) => t.copyWith(contextMask: null));
      case TaskField.appearance:
        _emoji.clear();
        await _save((t) => t.copyWith(color: null, emoji: null));
      case TaskField.url:
        _url.clear();
        await _save((t) => t.copyWith(url: null));
      case TaskField.attachments:
        break;
      case TaskField.target:
        await _save(
          (t) => t.copyWith(
            targetUnit: null,
            targetTotal: null,
            targetStart: null,
          ),
        );
      case TaskField.devices:
        await _save(
          (t) => t.copyWith(
            localOnly: false,
            visibleOn: DeviceVisibility.allDevices,
          ),
        );
    }
  }

  Future<void> _toggleDone(Task task) async {
    final actions = ref.read(taskActionsProvider);
    if (task.isDone) {
      await actions.reopen(task);
      return;
    }
    unawaited(actions.haptic());
    await actions.complete(task, AppLocalizations.of(context));
  }

  Future<void> _showMenu(Task task) async {
    final l10n = AppLocalizations.of(context);
    final actions = ref.read(taskActionsProvider);
    await showAppBottomSheet<void>(
      context,
      builder: (sheet) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (task.isOpen)
            SheetRow(
              label: l10n.taskActionWait,
              onTap: () {
                Navigator.of(sheet).pop();
                unawaited(actions.setWaiting(task, waiting: true));
              },
            ),
          if (task.isWaiting)
            SheetRow(
              label: l10n.taskActionResume,
              onTap: () {
                Navigator.of(sheet).pop();
                unawaited(actions.setWaiting(task, waiting: false));
              },
            ),
          if (!task.isDone)
            SheetRow(
              label: l10n.taskActionPostpone,
              onTap: () async {
                Navigator.of(sheet).pop();
                final date = await showPostponeSheet(
                  context,
                  today: ref.read(todayProvider),
                );
                if (date == null || !mounted) return;
                await actions.postpone(task, date, l10n);
              },
            ),
          SheetRow(
            label: l10n.taskActionDelete,
            destructive: true,
            onTap: () async {
              Navigator.of(sheet).pop();
              await actions.delete([task], l10n);
              if (mounted) context.closeScreen();
            },
          ),
          SizedBox(height: sheet.tokens.space.md),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(taskByIdProvider(widget.taskId));
    final task = async.value;
    _current = task;
    if (task != null && !_loaded) _loadTexts(task);
    final settings = ref.watch(taskListSettingsProvider);
    final steps = ref.watch(checklistOfProvider(widget.taskId)).value ?? [];
    final tagIds = ref.watch(tagIdsOfProvider(widget.taskId)).value ?? {};
    final hasFiles =
        ref
            .watch(
              attachmentsOfProvider(AttachmentOwnerType.task, widget.taskId),
            )
            .value
            ?.isNotEmpty ??
        false;
    final project = task?.projectId == null
        ? null
        : ref.watch(projectByIdProvider(task!.projectId!)).value;

    final Widget body;
    if (async.isLoading) {
      body = const SizedBox.shrink();
    } else if (task == null) {
      body = EmptyState(title: l10n.taskNotFound);
    } else {
      body = _form(
        context,
        task,
        settings,
        steps.isNotEmpty,
        tagIds,
        project,
        hasFiles: hasFiles,
      );
    }

    return PopScope(
      onPopInvokedWithResult: (didPop, result) => unawaited(_commitTexts()),
      child: Scaffold(
        backgroundColor: tokens.colors.background,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                      semanticLabel: l10n.actionBack,
                      child: AppIcon(
                        AppIcons.chevronLeft,
                        color: tokens.colors.text,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        l10n.taskDetailTitle,
                        style: tokens.typography.heading,
                      ),
                    ),
                    if (task != null)
                      AppIconButton(
                        icon: AppIcons.more,
                        onPressed: () => unawaited(_showMenu(task)),
                        semanticLabel: l10n.taskMenu,
                        size: 40,
                        style: IconButtonStyle.soft,
                      ),
                  ],
                ),
              ),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }

  Widget _form(
    BuildContext context,
    Task task,
    TaskListSettings settings,
    bool hasSteps,
    Set<String> tagIds,
    Project? project, {
    required bool hasFiles,
  }) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    bool shown(TaskField f) =>
        _opened.contains(f) ||
        (f == TaskField.tags
            ? tagIds.isNotEmpty
            : f == TaskField.attachments
            ? hasFiles
            : _filled(f, task, hasSteps: hasSteps));
    final hidden = [
      for (final field in TaskField.values)
        if (!shown(field)) field,
    ];

    return ListView(
      padding: EdgeInsets.fromLTRB(
        tokens.space.pageGutter,
        tokens.space.xs,
        tokens.space.pageGutter,
        tokens.space.xxl,
      ),
      children: [
        // The label sits above the row so the circle lines up with the input
        // box itself (both 44 dp tall), DNT-22.
        Padding(
          padding: EdgeInsets.only(bottom: tokens.space.xxs),
          child: Text(l10n.taskTitleLabel, style: tokens.typography.caption),
        ),
        Row(
          key: const Key('taskTitleRow'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Tappable(
              onTap: () => unawaited(_toggleDone(task)),
              selected: task.isDone,
              semanticLabel: l10n.taskToggleDone,
              child: AppCheck(task.isDone ? CheckState.done : CheckState.empty),
            ),
            Expanded(
              child: AppTextField(
                controller: _title,
                label: '',
                errorText: _titleMissing ? l10n.taskTitleRequired : null,
                focusNode: _titleFocus,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => unawaited(_commitTexts()),
              ),
            ),
          ],
        ),
        if (task.isWaiting)
          Padding(
            padding: EdgeInsets.only(top: tokens.space.xs),
            child: Text(
              l10n.taskStatusWaiting,
              style: tokens.typography.caption,
            ),
          ),
        SizedBox(height: tokens.space.md),
        if (project?.isPool ?? false)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.space.sm),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.taskRepeatable,
                    style: tokens.typography.body,
                  ),
                ),
                AppSwitch(
                  value: task.repeatable,
                  onChanged: (v) =>
                      unawaited(_save((t) => t.copyWith(repeatable: v))),
                  semanticLabel: l10n.taskRepeatable,
                ),
              ],
            ),
          ),
        if (shown(TaskField.duration))
          PickedValueCard(
            title: l10n.fieldDuration,
            value: task.estimateMin == null
                ? l10n.durationDefault(settings.defaultMinutes)
                : formatMinutes(Minutes(task.estimateMin!)),
            onPick: () => unawaited(_pickDuration()),
            onClear: () => unawaited(_clear(TaskField.duration)),
          ),
        if (shown(TaskField.notes))
          FieldCard(
            title: l10n.fieldNotes,
            onClear: () => unawaited(_clear(TaskField.notes)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppTextField(
                  controller: _notes,
                  label: '',
                  hint: l10n.notesHint,
                  focusNode: _notesFocus,
                  maxLines: 6,
                  autofocus: _opened.contains(TaskField.notes),
                  onChanged: (_) => setState(() {}),
                ),
                LinkList(text: _notes.text),
              ],
            ),
          ),
        TimeRecordsCard(targetType: TimerTargetType.task, targetId: task.id),
        if (shown(TaskField.checklist))
          ChecklistCard(
            taskId: task.id,
            onClear: () => unawaited(_clear(TaskField.checklist)),
          ),
        if (shown(TaskField.priority))
          PriorityCard(
            priority: task.priority,
            system: settings.prioritySystem,
            onChanged: (v) => unawaited(_save((t) => t.copyWith(priority: v))),
            onClear: () => unawaited(_clear(TaskField.priority)),
          ),
        if (shown(TaskField.deadline) && task.deadline != null)
          DateCard(
            title: l10n.fieldDeadline,
            date: task.deadline!,
            onPick: () => unawaited(_pickDate(deadline: true)),
            onClear: () => unawaited(_clear(TaskField.deadline)),
          ),
        if (shown(TaskField.planned) && task.plannedDate != null)
          DateCard(
            title: l10n.fieldPlanned,
            date: task.plannedDate!,
            onPick: () => unawaited(_pickDate(deadline: false)),
            onClear: () => unawaited(_clear(TaskField.planned)),
          ),
        if (shown(TaskField.tags))
          TagsCard(
            taskId: task.id,
            onClear: () => unawaited(_clear(TaskField.tags)),
          ),
        if (shown(TaskField.energy))
          EnergyCard(
            energy: task.energy,
            onChanged: (v) => unawaited(_save((t) => t.copyWith(energy: v))),
            onClear: () => unawaited(_clear(TaskField.energy)),
          ),
        if (shown(TaskField.context))
          ContextCard(
            contexts: task.contexts,
            onChanged: (v) => unawaited(
              _save((t) => t.copyWith(contextMask: TaskContext.toMask(v))),
            ),
            onClear: () => unawaited(_clear(TaskField.context)),
          ),
        if (shown(TaskField.appearance))
          AppearanceCard(
            color: task.color,
            emoji: task.emoji,
            emojiController: _emoji,
            onColor: (v) => unawaited(_save((t) => t.copyWith(color: v))),
            onClear: () => unawaited(_clear(TaskField.appearance)),
          ),
        if (shown(TaskField.url))
          FieldCard(
            title: l10n.fieldUrl,
            onClear: () => unawaited(_clear(TaskField.url)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppTextField(
                  controller: _url,
                  label: l10n.urlHint,
                  focusNode: _urlFocus,
                  keyboardType: TextInputType.url,
                  textCapitalization: TextCapitalization.none,
                  autofocus: _opened.contains(TaskField.url),
                  onChanged: (_) => setState(() {}),
                ),
                LinkList(text: _url.text),
              ],
            ),
          ),
        if (shown(TaskField.attachments))
          AttachmentsCard(
            ownerType: AttachmentOwnerType.task,
            ownerId: task.id,
            hasAttachments: hasFiles,
            onClear: () => unawaited(_clear(TaskField.attachments)),
          ),
        if (shown(TaskField.target))
          TargetCard(
            task: task,
            onSave: (unit, total) => unawaited(
              _save(
                (t) => t.copyWith(
                  targetUnit: unit,
                  targetTotal: total,
                  targetStart: t.targetTotal == null
                      ? ref.read(todayProvider)
                      : t.targetStart,
                ),
              ),
            ),
            onClear: () => unawaited(_clear(TaskField.target)),
          ),
        if (shown(TaskField.devices))
          DevicesCard(
            visibleOn: task.visibleOn,
            localOnly: task.localOnly,
            onVisibleChanged: (v) =>
                unawaited(_save((t) => t.copyWith(visibleOn: v))),
            onLocalOnlyChanged: (v) =>
                unawaited(_save((t) => t.copyWith(localOnly: v))),
            onClear: () => unawaited(_clear(TaskField.devices)),
          ),
        if (hidden.isNotEmpty) ...[
          SizedBox(height: tokens.space.sm),
          Text(l10n.addFieldTitle, style: tokens.typography.caption),
          SizedBox(height: tokens.space.xs),
          Wrap(
            spacing: tokens.space.xs,
            runSpacing: tokens.space.xs,
            children: [
              for (final field in hidden)
                AppChip(
                  field.title(l10n),
                  onTap: () => unawaited(_addField(field)),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

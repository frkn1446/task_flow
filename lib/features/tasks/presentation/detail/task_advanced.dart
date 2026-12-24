import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/jobs/domain/job_draft.dart';
import 'package:task_flow/features/jobs/presentation/job_fields.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/presentation/form/routine_form_parts.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';
import 'package:task_flow/features/tasks/presentation/detail/task_field_cards.dart';
import 'package:task_flow/features/tasks/presentation/detail/task_target_card.dart';
import 'package:task_flow/features/tasks/presentation/task_list_settings.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/timer/presentation/time_records_card.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The fields of [task] under "Gelişmiş" that have a value.
Set<TaskField> filledTaskFields(WidgetRef ref, Task task) => {
  if (task.priority != null) TaskField.priority,
  if (task.deadline != null) TaskField.deadline,
  if ((ref.watch(tagIdsOfProvider(task.id)).value ?? const {}).isNotEmpty)
    TaskField.tags,
  if (task.energy != null) TaskField.energy,
  if (task.contextMask != null) TaskField.context,
  if (task.color != null || task.emoji != null) TaskField.appearance,
  if ((task.url ?? '').isNotEmpty) TaskField.url,
  if ((ref
              .watch(attachmentsOfProvider(AttachmentOwnerType.task, task.id))
              .value ??
          const [])
      .isNotEmpty)
    TaskField.attachments,
  if (task.localOnly || task.visibleOn != DeviceVisibility.allDevices)
    TaskField.devices,
  if (task.targetTotal != null) TaskField.target,
};

/// The line that stands in for "Gelişmiş" while it is closed.
String taskAdvancedSummary(
  AppLocalizations l10n,
  Task task,
  Set<TaskField> filled, {
  required bool hasRecords,
}) => [
  for (final f in TaskField.values)
    if (filled.contains(f))
      if (f == TaskField.deadline)
        '${f.title(l10n)} ${l10n.shortDate(task.deadline!)}'
      else
        f.title(l10n),
  if (hasRecords) l10n.timerSessionsTitle,
].join(' · ');

/// The fields of a task under "Gelişmiş" (DNT-34 E4): the ones with a value
/// as cards, the others behind "Alan ekle". Each change is saved at once.
class TaskAdvanced extends ConsumerStatefulWidget {
  const new({
    required this.task,
    required this.fields,
    required this.url,
    required this.emoji,
    required this.onEdit,
    super.key,
  });

  final Task task;
  final JobFields fields;

  /// Texts of the page; it saves them when it is left.
  final TextEditingController url;
  final TextEditingController emoji;

  /// Changes the task as it is stored right now.
  final Future<void> Function(Task Function(Task task) change) onEdit;

  @override
  ConsumerState<TaskAdvanced> createState() => _TaskAdvancedState();
}

class _TaskAdvancedState extends ConsumerState<TaskAdvanced> {
  /// Fields the user added in this visit but that are still empty.
  final _opened = <TaskField>{};

  void _save(Task Function(Task task) change) =>
      unawaited(widget.onEdit(change));

  /// The chip of [field] was pressed: a picker opens at once, the others
  /// show their card.
  void _add(TaskField field) {
    if (field == TaskField.deadline) {
      unawaited(_pickDeadline());
      return;
    }
    setState(() => _opened.add(field));
    if (field == TaskField.priority) _save((t) => t.copyWith(priority: 2));
  }

  Future<void> _pickDeadline() async {
    final result = await showAppDatePicker(
      context,
      today: ref.read(todayProvider),
      initial: widget.task.deadline,
    );
    if (result != null) _save((t) => t.copyWith(deadline: result.date));
  }

  Future<void> _pickDay() async {
    final today = ref.read(todayProvider);
    final result = await showAppDatePicker(
      context,
      today: today,
      initial: widget.fields.date ?? today,
    );
    if (result != null) widget.fields.plan(result.date, today: today);
  }

  /// Hides the card of [field] and empties it.
  void _clear(TaskField field) {
    setState(() => _opened.remove(field));
    switch (field) {
      case TaskField.priority:
        _save((t) => t.copyWith(priority: null));
      case TaskField.deadline:
        _save((t) => t.copyWith(deadline: null));
      case TaskField.tags:
        unawaited(
          ref
              .read(tagRepositoryProvider)
              .setTaskTags(widget.task.id, <String>{}),
        );
      case TaskField.energy:
        _save((t) => t.copyWith(energy: null));
      case TaskField.context:
        _save((t) => t.copyWith(contextMask: null));
      case TaskField.appearance:
        widget.emoji.clear();
        _save((t) => t.copyWith(color: null, emoji: null));
      case TaskField.url:
        widget.url.clear();
        _save((t) => t.copyWith(url: null));
      case TaskField.attachments:
        break;
      case TaskField.target:
        _save(
          (t) => t.copyWith(
            targetUnit: null,
            targetTotal: null,
            targetStart: null,
          ),
        );
      case TaskField.devices:
        _save(
          (t) => t.copyWith(
            localOnly: false,
            visibleOn: DeviceVisibility.allDevices,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final task = widget.task;
    final fields = widget.fields;
    final settings = ref.watch(taskListSettingsProvider);
    final filled = filledTaskFields(ref, task);
    final shown = {...filled, ..._opened};
    final pool =
        task.projectId != null &&
        (ref.watch(projectByIdProvider(task.projectId!)).value?.isPool ??
            false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldRow(
          label: l10n.jobOtherDay,
          value: fields.when == JobWhen.onDate && fields.date != null
              ? l10n.shortDate(fields.date!)
              : fields.when == JobWhen.today
              ? l10n.jobWhenToday
              : l10n.jobWhenLater,
          onTap: () => unawaited(_pickDay()),
        ),
        SizedBox(height: tokens.space.md),
        if (pool)
          SwitchRow(
            label: l10n.taskRepeatable,
            value: task.repeatable,
            onChanged: (v) => _save((t) => t.copyWith(repeatable: v)),
          ),
        for (final field in TaskField.values)
          if (shown.contains(field)) _card(field, settings, filled),
        TimeRecordsCard(targetType: TimerTargetType.task, targetId: task.id),
        if (shown.length < TaskField.values.length) ...[
          Text(l10n.addFieldTitle, style: tokens.typography.caption),
          SizedBox(height: tokens.space.xs),
          Wrap(
            spacing: tokens.space.xs,
            runSpacing: tokens.space.xs,
            children: [
              for (final field in TaskField.values)
                if (!shown.contains(field))
                  AppChip(field.title(l10n), onTap: () => _add(field)),
            ],
          ),
        ],
      ],
    );
  }

  Widget _card(
    TaskField field,
    TaskListSettings settings,
    Set<TaskField> filled,
  ) {
    final l10n = AppLocalizations.of(context);
    final task = widget.task;
    void clear() => _clear(field);
    return switch (field) {
      TaskField.priority => PriorityCard(
        priority: task.priority,
        system: settings.prioritySystem,
        onChanged: (v) => _save((t) => t.copyWith(priority: v)),
        onClear: clear,
      ),
      TaskField.deadline => DateCard(
        title: l10n.fieldDeadline,
        date: task.deadline!,
        onPick: () => unawaited(_pickDeadline()),
        onClear: clear,
      ),
      TaskField.tags => TagsCard(taskId: task.id, onClear: clear),
      TaskField.energy => EnergyCard(
        energy: task.energy,
        onChanged: (v) => _save((t) => t.copyWith(energy: v)),
        onClear: clear,
      ),
      TaskField.context => ContextCard(
        contexts: task.contexts,
        onChanged: (v) =>
            _save((t) => t.copyWith(contextMask: TaskContext.toMask(v))),
        onClear: clear,
      ),
      TaskField.appearance => AppearanceCard(
        color: task.color,
        emoji: task.emoji,
        emojiController: widget.emoji,
        onColor: (v) => _save((t) => t.copyWith(color: v)),
        onClear: clear,
      ),
      TaskField.url => FieldCard(
        title: l10n.fieldUrl,
        onClear: clear,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              controller: widget.url,
              label: l10n.urlHint,
              keyboardType: TextInputType.url,
              textCapitalization: TextCapitalization.none,
              autofocus: !filled.contains(TaskField.url),
              onChanged: (_) => setState(() {}),
            ),
            LinkList(text: widget.url.text),
          ],
        ),
      ),
      TaskField.attachments => AttachmentsCard(
        ownerType: AttachmentOwnerType.task,
        ownerId: task.id,
        hasAttachments: filled.contains(TaskField.attachments),
        onClear: clear,
      ),
      TaskField.target => TargetCard(
        task: task,
        onSave: (unit, total) {
          final today = ref.read(todayProvider);
          _save(
            (t) => t.copyWith(
              targetUnit: unit,
              targetTotal: total,
              targetStart: t.targetTotal == null ? today : t.targetStart,
            ),
          );
        },
        onClear: clear,
      ),
      TaskField.devices => DevicesCard(
        visibleOn: task.visibleOn,
        localOnly: task.localOnly,
        onVisibleChanged: (v) => _save((t) => t.copyWith(visibleOn: v)),
        onLocalOnlyChanged: (v) => _save((t) => t.copyWith(localOnly: v)),
        onClear: clear,
      ),
    };
  }
}

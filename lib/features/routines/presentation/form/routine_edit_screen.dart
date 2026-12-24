import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/inbox/presentation/move_to_project_sheet.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/presentation/form/routine_form_parts.dart';
import 'package:task_flow/features/routines/presentation/form/routine_rule_editor.dart';
import 'package:task_flow/features/routines/presentation/form/routine_steps_editor.dart';
import 'package:task_flow/features/routines/presentation/routine_labels.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/routines/presentation/routine_templates_actions.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachments_section.dart';
import 'package:task_flow/features/tasks/presentation/task_labels.dart';
import 'package:task_flow/features/tasks/presentation/task_list_settings.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the edit page of routine [id].
String routineEditLocation(String id) => '/routines/$id';

/// The edit page of one routine (ROADMAP 1.5.3): kind, repeat rule (every
/// type), time of day, estimate, steps, project link, behaviour switches,
/// attachments. Saves with the button; delete goes to the trash with undo.
class RoutineEditScreen extends ConsumerStatefulWidget {
  const new({required this.routineId, super.key});

  final String routineId;

  @override
  ConsumerState<RoutineEditScreen> createState() => _RoutineEditScreenState();
}

class _RoutineEditScreenState extends ConsumerState<RoutineEditScreen> {
  final _title = TextEditingController();
  final _emoji = TextEditingController();
  final _notes = TextEditingController();
  final _estimate = TextEditingController();
  final _exact = TextEditingController();

  Routine? _loaded;
  RuleDraft? _rule;
  late RoutineKind _kind;
  late LogicalDate _start;
  LogicalDate? _end;
  late TimeMode _timeMode;
  late DayPart _dayPart;
  late AdvanceMode _advance;
  int? _color;
  int? _priority;
  String? _projectId;
  late bool _carry;
  late bool _locked;
  late bool _remind;
  late bool _active;
  bool _missing = false;
  bool _showErrors = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    for (final c in [_title, _emoji, _notes, _estimate, _exact]) {
      c.dispose();
    }
    _rule?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final routine = await ref
        .read(routineRepositoryProvider)
        .get(widget.routineId);
    if (!mounted) return;
    setState(() {
      if (routine == null) {
        _missing = true;
        return;
      }
      _loaded = routine;
      _title.text = routine.title;
      _emoji.text = routine.emoji ?? '';
      _notes.text = routine.notes ?? '';
      _estimate.text = routine.estimateMin == null
          ? ''
          : '${routine.estimateMin}';
      _exact.text = routine.exactTime == null
          ? ''
          : formatClock(routine.exactTime!);
      _rule = RuleDraft(routine.rule);
      _kind = routine.kind;
      _start = routine.startDate;
      _end = routine.endDate;
      _timeMode = routine.timeMode;
      _dayPart = routine.dayPart ?? DayPart.morning;
      _advance = routine.advanceMode;
      _color = routine.color;
      _priority = routine.priority;
      _projectId = routine.projectId;
      _carry = routine.carryOver;
      _locked = routine.continueOnLocked;
      _remind = routine.remind;
      _active = routine.active;
    });
  }

  bool get _titleMissing => _title.text.trim().isEmpty;

  /// `null` for an empty estimate, `-1` for unusable text.
  int? get _estimateValue {
    final text = _estimate.text.trim();
    if (text.isEmpty) return null;
    final value = int.tryParse(text);
    return value == null || value < 1 ? -1 : value;
  }

  bool get _estimateInvalid => _estimateValue == -1;

  int? get _exactValue => parseClock(_exact.text);

  bool get _exactInvalid => _timeMode == TimeMode.exact && _exactValue == null;

  Future<void> _guard(String what, Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error('routines', what, error: error, stackTrace: stack);
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    final rule = _rule!.toRule();
    if (_titleMissing || rule == null || _estimateInvalid || _exactInvalid) {
      setState(() => _showErrors = true);
      return;
    }
    final routine = _loaded!;
    final updated = routine.copyWith(
      title: _title.text,
      emoji: _emoji.text,
      notes: _notes.text,
      kind: _kind,
      rule: rule,
      startDate: _start,
      endDate: _end != null && _end!.isBefore(_start) ? _start : _end,
      timeMode: _timeMode,
      dayPart: _timeMode == TimeMode.dayPart ? _dayPart : null,
      exactTime: _timeMode == TimeMode.exact ? _exactValue : null,
      estimateMin: _kind.hasSteps ? null : _estimateValue,
      priority: _priority,
      projectId: _projectId,
      advanceMode: _advance,
      carryOver: _carry,
      continueOnLocked: _locked,
      remind: _remind,
      active: _active,
      color: _color,
    );
    await _guard('Saving routine ${routine.id} failed', () async {
      await ref.read(routineRepositoryProvider).update(updated);
      if (mounted) context.closeScreen();
    });
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.routineDeleteConfirmTitle,
      message: l10n.routineDeleteConfirmMessage,
      confirmLabel: l10n.routineDelete,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final id = widget.routineId;
    final work = ref.read(workServiceProvider);
    final undo = ref.read(undoSnackbarServiceProvider);
    await _guard('Deleting routine $id failed', () async {
      final change = await work.deleteRoutine(id);
      if (mounted) context.closeScreen();
      await undo.show(l10n.routineDeleted, onUndo: change.undo);
    });
  }

  Future<void> _pickDate({required bool end}) async {
    final result = await showAppDatePicker(
      context,
      today: ref.read(todayProvider),
      initial: end ? _end : _start,
      allowClear: end,
    );
    if (result == null || !mounted) return;
    setState(() {
      if (end) {
        _end = result.date;
      } else if (result.date != null) {
        _start = result.date!;
      }
    });
  }

  Future<void> _pickProject() async {
    final l10n = AppLocalizations.of(context);
    final choice = await showProjectPickerSheet(
      context,
      title: l10n.routineProjectLabel,
    );
    if (choice?.value != null && mounted) {
      setState(() => _projectId = choice!.value!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final Widget body;
    if (_missing) {
      body = EmptyState(title: l10n.routineNotFound);
    } else if (_loaded == null) {
      body = const SizedBox.shrink();
    } else {
      body = _form(context);
    }
    return Scaffold(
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
                      l10n.routineEditTitle,
                      style: tokens.typography.heading,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }

  Widget _form(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final gap = SizedBox(height: tokens.space.md);
    final system = ref.watch(taskListSettingsProvider).prioritySystem;
    final project = _projectId == null
        ? null
        : ref
              .watch(projectsProvider)
              .value
              ?.where((p) => p.id == _projectId)
              .firstOrNull;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        tokens.space.pageGutter,
        tokens.space.xs,
        tokens.space.pageGutter,
        tokens.space.xxl,
      ),
      children: [
        AppTextField(
          controller: _title,
          label: l10n.routineNameLabel,
          hint: l10n.routineNameHint,
          errorText: _showErrors && _titleMissing
              ? l10n.routineNameRequired
              : null,
          onChanged: (_) {
            if (_showErrors) setState(() {});
          },
        ),
        gap,
        ChoiceRow<RoutineKind>(
          label: l10n.routineKindLabel,
          choices: [
            for (final kind in RoutineKind.values)
              Choice(kind, l10n.kindTitle(kind)),
          ],
          selected: _kind,
          onChanged: (kind) => setState(() => _kind = kind),
        ),
        SizedBox(height: tokens.space.xxs),
        Text(l10n.kindHint(_kind), style: tokens.typography.meta),
        gap,
        AppTextField(
          controller: _emoji,
          label: l10n.routineEmojiLabel,
          textCapitalization: TextCapitalization.none,
        ),
        gap,
        ColorSwatchRow(
          label: l10n.routineColorLabel,
          selected: _color,
          colorLabel: l10n.routineColorOption,
          onChanged: (index) => setState(() => _color = index),
        ),
        gap,
        AppTextField(
          controller: _notes,
          label: l10n.routineNotesLabel,
          maxLines: 5,
        ),
        gap,
        SectionHeader(l10n.routineRepeatTitle),
        RuleEditor(
          draft: _rule!,
          showErrors: _showErrors,
          onChanged: () => setState(() {}),
        ),
        gap,
        FieldRow(
          label: l10n.routineStartLabel,
          value: l10n.shortDate(_start),
          onTap: () => unawaited(_pickDate(end: false)),
        ),
        gap,
        FieldRow(
          label: l10n.routineEndLabel,
          value: _end == null ? l10n.routineEndNone : l10n.shortDate(_end!),
          onTap: () => unawaited(_pickDate(end: true)),
          onClear: _end == null ? null : () => setState(() => _end = null),
          clearLabel: l10n.routineEndNone,
        ),
        gap,
        SectionHeader(l10n.routineTimeLabel),
        ChoiceRow<TimeMode>(
          label: l10n.routineTimeLabel,
          choices: [
            for (final mode in TimeMode.values)
              Choice(mode, l10n.timeModeTitle(mode)),
          ],
          selected: _timeMode,
          onChanged: (mode) => setState(() => _timeMode = mode),
        ),
        if (_timeMode == TimeMode.dayPart) ...[
          SizedBox(height: tokens.space.sm),
          ChoiceRow<DayPart>(
            label: l10n.timeModeDayPart,
            choices: [
              for (final part in DayPart.values)
                Choice(part, l10n.dayPartTitle(part)),
            ],
            selected: _dayPart,
            onChanged: (part) => setState(() => _dayPart = part),
          ),
        ],
        if (_timeMode == TimeMode.exact) ...[
          SizedBox(height: tokens.space.sm),
          AppTextField(
            controller: _exact,
            label: l10n.routineExactTimeLabel,
            keyboardType: TextInputType.datetime,
            errorText: _showErrors && _exactInvalid
                ? l10n.routineExactTimeInvalid
                : null,
            onChanged: (_) {
              if (_showErrors) setState(() {});
            },
          ),
        ],
        gap,
        if (_kind.hasSteps) ...[
          SectionHeader(l10n.routineStepsTitle),
          Text(l10n.routineEstimateFromSteps, style: tokens.typography.meta),
          SizedBox(height: tokens.space.xs),
          RoutineStepsEditor(routineId: widget.routineId, kind: _kind),
        ] else
          AppTextField(
            controller: _estimate,
            label: l10n.routineEstimateLabel,
            keyboardType: TextInputType.number,
            errorText: _showErrors && _estimateInvalid
                ? l10n.routineEstimateInvalid
                : null,
          ),
        gap,
        ChoiceRow<int?>(
          label: l10n.routinePriorityLabel,
          choices: [
            Choice(null, l10n.routinePriorityNone),
            for (final level in system.levels)
              Choice(level, l10n.priorityTitle(system, level)),
          ],
          selected: _priority,
          onChanged: (value) => setState(() => _priority = value),
        ),
        gap,
        FieldRow(
          label: l10n.routineProjectLabel,
          value: project?.name ?? l10n.routineProjectNone,
          onTap: () => unawaited(_pickProject()),
          onClear: _projectId == null
              ? null
              : () => setState(() => _projectId = null),
          clearLabel: l10n.routineProjectNone,
        ),
        gap,
        SectionHeader(l10n.routineBehaviourTitle),
        if (_kind == RoutineKind.chain)
          ChoiceRow<AdvanceMode>(
            label: l10n.routineAdvanceLabel,
            choices: [
              for (final mode in AdvanceMode.values)
                Choice(mode, l10n.advanceTitle(mode)),
            ],
            selected: _advance,
            onChanged: (mode) => setState(() => _advance = mode),
          ),
        SwitchRow(
          label: l10n.routineCarryOver,
          value: _carry,
          onChanged: (v) => setState(() => _carry = v),
        ),
        SwitchRow(
          label: l10n.routineContinueOnLocked,
          value: _locked,
          onChanged: (v) => setState(() => _locked = v),
        ),
        SwitchRow(
          label: l10n.routineRemind,
          value: _remind,
          onChanged: (v) => setState(() => _remind = v),
        ),
        SwitchRow(
          label: l10n.routineActive,
          value: _active,
          onChanged: (v) => setState(() => _active = v),
        ),
        gap,
        SectionHeader(l10n.fieldAttachments),
        AttachmentsSection(
          ownerType: AttachmentOwnerType.routine,
          ownerId: widget.routineId,
        ),
        SizedBox(height: tokens.space.lg),
        AppButton(
          label: l10n.routineSave,
          expand: true,
          onPressed: _busy ? null : () => unawaited(_save()),
        ),
        SizedBox(height: tokens.space.sm),
        AppButton(
          label: l10n.routineSaveTemplate,
          kind: ButtonKind.soft,
          expand: true,
          onPressed: _busy
              ? null
              : () => unawaited(
                  saveRoutineAsTemplate(context, ref, widget.routineId),
                ),
        ),
        SizedBox(height: tokens.space.sm),
        AppButton(
          label: l10n.routineDelete,
          kind: ButtonKind.danger,
          expand: true,
          onPressed: _busy ? null : () => unawaited(_delete()),
        ),
      ],
    );
  }
}

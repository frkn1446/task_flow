import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/jobs/presentation/job_fields.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/presentation/form/routine_form_parts.dart';
import 'package:task_flow/features/routines/presentation/form/routine_rule_editor.dart';
import 'package:task_flow/features/routines/presentation/routine_labels.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachments_section.dart';
import 'package:task_flow/features/tasks/presentation/task_labels.dart';
import 'package:task_flow/features/tasks/presentation/task_list_settings.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// What is filled in under "Gelişmiş", for the line that stands in for it
/// while it is closed.
String routineAdvancedSummary(
  AppLocalizations l10n,
  Routine r,
  JobFields fields, {
  required PrioritySystem system,
  required bool hasFiles,
}) => [
  if (!r.active) l10n.routineStatusInactive,
  if (fields.special case final rule?) l10n.ruleSummary(rule),
  if (r.timeMode == TimeMode.dayPart && r.dayPart != null)
    l10n.dayPartTitle(r.dayPart!),
  if (r.endDate != null)
    '${l10n.routineEndLabel} ${l10n.shortDate(r.endDate!)}',
  if (r.priority != null) l10n.priorityTitle(system, r.priority!),
  if (r.carryOver) l10n.routineCarryOver,
  if (r.continueOnLocked) l10n.routineContinueOnLocked,
  if (hasFiles) l10n.fieldAttachments,
].join(' · ');

/// The fields of a routine under "Gelişmiş" (DNT-34 E4). They are saved with
/// the page.
class RoutineAdvanced extends ConsumerWidget {
  const new({
    required this.routine,
    required this.fields,
    required this.emoji,
    required this.onChanged,
    super.key,
  });

  /// The routine with the changes made so far.
  final Routine routine;
  final JobFields fields;
  final TextEditingController emoji;
  final ValueChanged<Routine> onChanged;

  Future<void> _pickDate(
    BuildContext context,
    WidgetRef ref, {
    required bool end,
  }) async {
    final result = await showAppDatePicker(
      context,
      today: ref.read(todayProvider),
      initial: end ? routine.endDate : routine.startDate,
      allowClear: end,
    );
    if (result == null || !context.mounted) return;
    if (end) {
      onChanged(routine.copyWith(endDate: result.date));
    } else if (result.date != null) {
      onChanged(routine.copyWith(startDate: result.date!));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final gap = SizedBox(height: context.tokens.space.md);
    final system = ref.watch(taskListSettingsProvider).prioritySystem;
    final r = routine;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SpecialRuleEditor(
          rule: fields.special,
          showErrors: fields.showErrors,
          onChanged: fields.setSpecial,
        ),
        gap,
        FieldRow(
          label: l10n.routineStartLabel,
          value: l10n.shortDate(r.startDate),
          onTap: () => unawaited(_pickDate(context, ref, end: false)),
        ),
        gap,
        FieldRow(
          label: l10n.routineEndLabel,
          value: r.endDate == null
              ? l10n.routineEndNone
              : l10n.shortDate(r.endDate!),
          onTap: () => unawaited(_pickDate(context, ref, end: true)),
          onClear: r.endDate == null
              ? null
              : () => onChanged(r.copyWith(endDate: null)),
          clearLabel: l10n.routineEndNone,
        ),
        gap,
        // An exact hour says more than a part of the day.
        if (fields.time.text.trim().isEmpty) ...[
          ChoiceRow<DayPart?>(
            label: l10n.jobDayPart,
            choices: [
              Choice(null, l10n.jobDayPartNone),
              for (final part in DayPart.values)
                Choice(part, l10n.dayPartTitle(part)),
            ],
            selected: r.timeMode == TimeMode.dayPart ? r.dayPart : null,
            onChanged: (part) => onChanged(
              r.copyWith(
                timeMode: part == null ? TimeMode.none : TimeMode.dayPart,
                dayPart: part,
              ),
            ),
          ),
          gap,
        ],
        ChoiceRow<int?>(
          label: l10n.routinePriorityLabel,
          choices: [
            Choice(null, l10n.routinePriorityNone),
            for (final level in system.levels)
              Choice(level, l10n.priorityTitle(system, level)),
          ],
          selected: r.priority,
          onChanged: (value) => onChanged(r.copyWith(priority: value)),
        ),
        gap,
        AppTextField(
          controller: emoji,
          label: l10n.routineEmojiLabel,
          textCapitalization: TextCapitalization.none,
        ),
        gap,
        ColorSwatchRow(
          label: l10n.routineColorLabel,
          selected: r.color,
          colorLabel: l10n.routineColorOption,
          onChanged: (index) => onChanged(r.copyWith(color: index)),
        ),
        gap,
        if (r.kind == RoutineKind.chain)
          ChoiceRow<AdvanceMode>(
            label: l10n.routineAdvanceLabel,
            choices: [
              for (final mode in AdvanceMode.values)
                Choice(mode, l10n.advanceTitle(mode)),
            ],
            selected: r.advanceMode,
            onChanged: (mode) => onChanged(r.copyWith(advanceMode: mode)),
          ),
        SwitchRow(
          label: l10n.routineCarryOver,
          value: r.carryOver,
          onChanged: (v) => onChanged(r.copyWith(carryOver: v)),
        ),
        SwitchRow(
          label: l10n.routineContinueOnLocked,
          value: r.continueOnLocked,
          onChanged: (v) => onChanged(r.copyWith(continueOnLocked: v)),
        ),
        SwitchRow(
          label: l10n.routineRemind,
          value: r.remind,
          onChanged: (v) => onChanged(r.copyWith(remind: v)),
        ),
        SwitchRow(
          label: l10n.routineActive,
          value: r.active,
          onChanged: (v) => onChanged(r.copyWith(active: v)),
        ),
        gap,
        SectionHeader(l10n.fieldAttachments),
        AttachmentsSection(
          ownerType: AttachmentOwnerType.routine,
          ownerId: r.id,
        ),
      ],
    );
  }
}

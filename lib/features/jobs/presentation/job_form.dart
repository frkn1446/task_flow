import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/inbox/presentation/move_to_project_sheet.dart';
import 'package:task_flow/features/jobs/domain/job_draft.dart';
import 'package:task_flow/features/jobs/presentation/job_fields.dart';
import 'package:task_flow/features/jobs/presentation/job_form_parts.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/presentation/form/routine_form_parts.dart';
import 'package:task_flow/features/routines/presentation/routine_labels.dart';
import 'package:task_flow/features/tasks/presentation/detail/task_field_cards.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The fields a job is asked for, the same for adding and editing, for a
/// task and a routine (DNT-34 E): Ad, Ne zaman and Süre, and under the
/// folded "Ayrıntılar" the time, project, steps and note.
class JobForm extends ConsumerStatefulWidget {
  const new({
    required this.fields,
    this.autofocus = false,
    this.detailsOpen = false,
    this.focusSteps = false,
    this.stepCount = 0,
    this.stepsEditor,
    this.stepsMinutes,
    this.onSubmitted,
    super.key,
  });

  final JobFields fields;

  /// Opens the keyboard on the name.
  final bool autofocus;

  /// "Ayrıntılar" starts open.
  final bool detailsOpen;

  /// Opens the keyboard on the steps ("alt adımlara böl").
  final bool focusSteps;

  /// How many steps are already there.
  final int stepCount;

  /// The list of the steps that are already there; it takes the place of
  /// the text field for new ones.
  final Widget? stepsEditor;

  /// What the steps add up to, when they have lengths.
  final int? stepsMinutes;

  /// "Done" on the keyboard under the name.
  final VoidCallback? onSubmitted;

  @override
  ConsumerState<JobForm> createState() => _JobFormState();
}

class _JobFormState extends ConsumerState<JobForm> {
  late bool _details = widget.detailsOpen;

  JobFields get _fields => widget.fields;

  Future<void> _pickProject() async {
    final choice = await showProjectPickerSheet(
      context,
      title: AppLocalizations.of(context).jobProject,
      withInbox: true,
    );
    if (choice != null && mounted) _fields.projectId = choice.value?.id;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _fields,
    builder: (context, _) {
      final tokens = context.tokens;
      final l10n = AppLocalizations.of(context);
      final gap = SizedBox(height: tokens.space.md);
      final f = _fields;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppTextField(
            key: const ValueKey('job-name'),
            controller: f.title,
            label: l10n.jobName,
            hint: l10n.jobNameHint,
            autofocus: widget.autofocus,
            // A long name wraps instead of running out of the box.
            maxLines: 3,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.done,
            errorText: f.showErrors && f.titleMissing
                ? l10n.jobNameRequired
                : null,
            onChanged: (_) => f.typed(),
            onSubmitted: (_) => widget.onSubmitted?.call(),
          ),
          gap,
          ChoiceRow<JobWhen>(
            label: l10n.jobWhen,
            choices: [
              Choice(JobWhen.today, l10n.jobWhenToday),
              if (f.when == JobWhen.onDate && f.date != null)
                Choice(JobWhen.onDate, l10n.shortDate(f.date!)),
              Choice(JobWhen.later, l10n.jobWhenLater),
              Choice(JobWhen.repeat, l10n.jobWhenRepeat),
            ],
            selected: f.when,
            onChanged: (v) => f.when = v,
          ),
          if (f.when == JobWhen.repeat) ...[
            SizedBox(height: tokens.space.xs),
            if (f.special case final rule?)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.ruleSummary(rule),
                      style: tokens.typography.body,
                    ),
                  ),
                  AppChip(l10n.jobPickDays, onTap: () => f.special = null),
                ],
              )
            else
              DayButtons(
                selected: f.days,
                onToggle: f.toggleDay,
                errorText: f.showErrors && f.daysMissing
                    ? l10n.ruleWeeklyNeedsDay
                    : null,
              ),
          ],
          gap,
          DurationChoice(
            minutes: f.minutes,
            // The steps of a task have no lengths.
            stepsMinutes: f.when == JobWhen.repeat ? widget.stepsMinutes : null,
            onChanged: (v) => f.minutes = v,
          ),
          SizedBox(height: tokens.space.sm),
          FoldHeader(
            key: const ValueKey('job-details'),
            title: l10n.jobDetails,
            open: _details,
            summary: _summary(l10n),
            onTap: () => setState(() => _details = !_details),
          ),
          if (_details) ..._detailFields(context, l10n) else ?_restNote(l10n),
        ],
      );
    },
  );

  Project? _project() => _fields.projectId == null
      ? null
      : ref
            .watch(projectsProvider)
            .value
            ?.where((p) => p.id == _fields.projectId)
            .firstOrNull;

  /// "Proje beklemede: Bugün'de görünmez" for a task; a routine keeps its
  /// own days whatever its project does.
  Widget? _restNote(AppLocalizations l10n) {
    final project = _project();
    if (project == null || _fields.when == JobWhen.repeat) return null;
    final note = l10n.restingNote(project.status);
    if (note == null) return null;
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.only(top: tokens.space.xs),
      child: Text(note, style: tokens.typography.meta),
    );
  }

  /// What is filled in under the closed "Ayrıntılar".
  String _summary(AppLocalizations l10n) {
    final f = _fields;
    final steps = widget.stepCount + stepLines(f.steps.text).length;
    return [
      if (f.asksTime && f.time.text.trim().isNotEmpty) f.time.text.trim(),
      ?_project()?.name,
      if (steps > 0) l10n.routineTemplateSteps(steps),
      if (f.note.text.trim().isNotEmpty) l10n.jobNote,
    ].join(' · ');
  }

  List<Widget> _detailFields(BuildContext context, AppLocalizations l10n) {
    final gap = SizedBox(height: context.tokens.space.md);
    final f = _fields;
    final project = _project();
    return [
      if (f.asksTime) ...[
        AppTextField(
          key: const ValueKey('job-time'),
          controller: f.time,
          label: l10n.jobTime,
          hint: l10n.jobTimeHint,
          keyboardType: TextInputType.datetime,
          errorText: f.showErrors && f.timeInvalid ? l10n.jobTimeInvalid : null,
          onChanged: (_) => f.typed(),
        ),
        gap,
      ],
      FieldRow(
        label: l10n.jobProject,
        value: switch (project) {
          final Project p when p.emoji != null => '${p.emoji} ${p.name}',
          final Project p => p.name,
          null when f.when == JobWhen.repeat => l10n.routineProjectNone,
          null => l10n.inboxTitle,
        },
        onTap: () => unawaited(_pickProject()),
      ),
      ?_restNote(l10n),
      gap,
      widget.stepsEditor ??
          AppTextField(
            key: const ValueKey('job-steps'),
            controller: f.steps,
            label: l10n.jobSteps,
            hint: l10n.jobStepsHint,
            maxLines: 8,
            autofocus: widget.focusSteps,
          ),
      gap,
      AppTextField(
        key: const ValueKey('job-note'),
        controller: f.note,
        label: l10n.jobNote,
        hint: l10n.notesHint,
        maxLines: 6,
        onChanged: (_) => f.typed(),
      ),
      LinkList(text: f.note.text),
      gap,
    ];
  }
}

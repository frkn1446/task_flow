import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/jobs/domain/job_draft.dart';
import 'package:task_flow/features/jobs/presentation/job_fields.dart';
import 'package:task_flow/features/jobs/presentation/job_form.dart';
import 'package:task_flow/features/jobs/presentation/job_form_parts.dart';
import 'package:task_flow/features/jobs/presentation/job_providers.dart';
import 'package:task_flow/features/jobs/presentation/job_saver.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_entries.dart';
import 'package:task_flow/features/routines/presentation/form/routine_advanced.dart';
import 'package:task_flow/features/routines/presentation/form/routine_steps_editor.dart';
import 'package:task_flow/features/routines/presentation/routine_actions.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/routines/presentation/routine_templates_actions.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_list_settings.dart';
import 'package:task_flow/features/tasks/presentation/task_sheets.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the edit page of routine [id].
String routineEditLocation(String id) => '/routines/$id';

/// The edit page of a routine (DNT-34 E4): the add form filled in, and the
/// other fields under "Gelişmiş". "Kaydet" saves and closes; leaving the
/// page saves as well, so nothing typed is lost.
class RoutineEditScreen extends ConsumerStatefulWidget {
  const new({required this.routineId, super.key});

  final String routineId;

  @override
  ConsumerState<RoutineEditScreen> createState() => _RoutineEditScreenState();
}

class _RoutineEditScreenState extends ConsumerState<RoutineEditScreen> {
  final _emoji = TextEditingController();

  /// What the closing page needs: `ref` is off limits by then.
  late final JobSaver _saver;
  late AppLocalizations _l10n;
  late LogicalDate _today;
  JobFields? _fields;

  /// The routine as it was, and with the "Gelişmiş" changes made so far.
  late Routine _before;
  late Routine _edited;
  late JobDraft _draft;
  bool _missing = false;
  bool _advanced = false;

  @override
  void initState() {
    super.initState();
    _saver = JobSaver(
      service: ref.read(jobFormServiceProvider),
      undo: ref.read(undoSnackbarServiceProvider),
      logger: ref.read(appLoggerProvider),
    );
    unawaited(_load());
  }

  @override
  void dispose() {
    _leave();
    _emoji.dispose();
    _fields?.dispose();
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
      _before = _edited = routine;
      _emoji.text = routine.emoji ?? '';
      final fields = _fields = JobFields.ofRoutine(routine);
      _draft = fields.leave(title: routine.title);
    });
  }

  Routine get _result {
    final emoji = _emoji.text.trim();
    return _edited.copyWith(emoji: emoji.isEmpty ? null : emoji);
  }

  void _store(JobDraft draft) {
    final result = _result;
    if (draft.sameAs(_draft) && result == _before) {
      _saver.done = true;
      return;
    }
    final today = _today;
    unawaited(
      _saver.save(
        what: 'routine ${_before.id}',
        message: _l10n.jobNowOnce(draft.title),
        action: (service) => service.saveRoutine(result, draft, today: today),
      ),
    );
  }

  void _save() {
    final draft = _fields?.submit();
    if (draft == null) {
      // The error may be in the closed part.
      if (_fields?.specialInvalid ?? false) setState(() => _advanced = true);
      return;
    }
    _store(draft);
    context.closeScreen();
  }

  /// Keeps what was typed when the page is left without "Kaydet".
  void _leave() {
    final fields = _fields;
    if (fields == null || _saver.done) return;
    _store(fields.leave(title: _before.title, timeMin: _before.exactTime));
  }

  Future<void> _menu() async {
    final l10n = _l10n;
    await showRowMenu(
      context,
      title: _before.title,
      items: [
        (
          label: l10n.routineSaveTemplate,
          onTap: () =>
              unawaited(saveRoutineAsTemplate(context, ref, widget.routineId)),
          destructive: false,
        ),
        (
          label: l10n.taskActionDelete,
          onTap: () {
            _saver.done = true;
            unawaited(deleteRoutine(context, ref, _before));
            context.closeScreen();
          },
          destructive: true,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = _l10n = AppLocalizations.of(context);
    _today = ref.watch(todayProvider);
    final fields = _fields;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _leave();
      },
      child: JobEditFrame(
        onBack: context.closeScreen,
        onMenu: fields == null ? null : () => unawaited(_menu()),
        onSave: _save,
        empty: _missing
            ? EmptyState(title: l10n.routineNotFound)
            : fields == null
            ? const SizedBox.shrink()
            : null,
        children: fields == null
            ? const []
            : [
                ListenableBuilder(
                  listenable: fields,
                  builder: (context, _) => _form(context, l10n, fields),
                ),
              ],
      ),
    );
  }

  Widget _form(BuildContext context, AppLocalizations l10n, JobFields fields) {
    final id = widget.routineId;
    final steps = _before.kind.hasSteps
        ? ref.watch(routineStepsProvider(id)).value ?? const []
        : null;
    final hasFiles =
        ref
            .watch(attachmentsOfProvider(AttachmentOwnerType.routine, id))
            .value
            ?.isNotEmpty ??
        false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JobForm(
          fields: fields,
          stepCount: steps?.length ?? 0,
          stepsEditor: steps == null
              ? null
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.jobSteps,
                      style: context.tokens.typography.caption,
                    ),
                    SizedBox(height: context.tokens.space.xxs),
                    RoutineStepsEditor(routineId: id, kind: _before.kind),
                  ],
                ),
          stepsMinutes: steps == null
              ? null
              : routineMinutes(
                  _before.copyWith(estimateMin: null),
                  steps,
                  weekday: _today.weekday,
                ),
        ),
        // A job that stops repeating becomes a task: these no longer apply.
        if (fields.when == JobWhen.repeat) ...[
          FoldHeader(
            key: const ValueKey('job-advanced'),
            title: l10n.jobAdvanced,
            open: _advanced,
            onTap: () => setState(() => _advanced = !_advanced),
            summary: routineAdvancedSummary(
              l10n,
              _edited,
              fields,
              system: ref.watch(taskListSettingsProvider).prioritySystem,
              hasFiles: hasFiles,
            ),
          ),
          if (_advanced)
            RoutineAdvanced(
              routine: _edited,
              fields: fields,
              emoji: _emoji,
              onChanged: (r) => setState(() => _edited = r),
            ),
        ],
      ],
    );
  }
}

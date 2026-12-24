import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/jobs/domain/job_draft.dart';
import 'package:task_flow/features/jobs/presentation/job_fields.dart';
import 'package:task_flow/features/jobs/presentation/job_form.dart';
import 'package:task_flow/features/jobs/presentation/job_providers.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The one sheet that adds a job (DNT-34 E): a task or, with "Tekrarla", a
/// routine. "Kaydet" adds it and closes; no other page opens.
Future<void> showJobAddSheet(
  BuildContext context, {
  JobWhen when = JobWhen.today,
  String? projectId,
}) => showAppBottomSheet<void>(
  context,
  title: AppLocalizations.of(context).jobAddTitle,
  builder: (_) => JobAddForm(when: when, projectId: projectId),
);

/// The content of the add sheet.
class JobAddForm extends ConsumerStatefulWidget {
  const new({this.when = JobWhen.today, this.projectId, super.key});

  final JobWhen when;
  final String? projectId;

  @override
  ConsumerState<JobAddForm> createState() => _JobAddFormState();
}

class _JobAddFormState extends ConsumerState<JobAddForm> {
  late final _fields = JobFields(
    when: widget.when,
    projectId: widget.projectId,
  );
  bool _saving = false;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final draft = _fields.submit();
    if (draft == null) return;
    setState(() => _saving = true);
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final undo = ref.read(undoSnackbarServiceProvider);
    try {
      final change = await ref
          .read(jobFormServiceProvider)
          .create(
            draft,
            today: ref.read(todayProvider),
            advance: AdvanceMode.fromStorage(
              ref.read(settingProvider(AppSettings.defaultAdvance)),
            ),
          );
      navigator.pop();
      unawaited(undo.show(l10n.jobAdded(draft.title), onUndo: change.undo));
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error('jobs', 'Adding failed', error: error, stackTrace: stack);
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        JobForm(
          fields: _fields,
          autofocus: true,
          onSubmitted: () => unawaited(_save()),
        ),
        SizedBox(height: tokens.space.xs),
        AppButton(
          key: const ValueKey('job-save'),
          label: AppLocalizations.of(context).jobSave,
          expand: true,
          onPressed: _saving ? null : () => unawaited(_save()),
        ),
      ],
    );
  }
}

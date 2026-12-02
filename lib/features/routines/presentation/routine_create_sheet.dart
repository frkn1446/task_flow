import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/presentation/form/routine_edit_screen.dart';
import 'package:task_flow/features/routines/presentation/routine_labels.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Opens the sheet that starts a routine: a name and a kind. The routine is
/// created with defaults and its edit page opens for the rest.
Future<void> showRoutineCreateSheet(
  BuildContext context, {
  String? projectId,
  RoutineKind kind = RoutineKind.single,
}) => showAppBottomSheet<void>(
  context,
  title: AppLocalizations.of(context).routinesNew,
  builder: (_) => _CreateForm(projectId: projectId, kind: kind),
);

class _CreateForm extends ConsumerStatefulWidget {
  const new({required this.projectId, required this.kind});

  final String? projectId;
  final RoutineKind kind;

  @override
  ConsumerState<_CreateForm> createState() => _CreateFormState();
}

class _CreateFormState extends ConsumerState<_CreateForm> {
  final _name = TextEditingController();
  late RoutineKind _kind = widget.kind;
  bool _showError = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_name.text.trim().isEmpty) {
      setState(() => _showError = true);
      return;
    }
    setState(() => _busy = true);
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);
    try {
      final advance = ref.read(settingProvider(AppSettings.defaultAdvance));
      final routine = await ref
          .read(routineRepositoryProvider)
          .create(
            title: _name.text,
            kind: _kind,
            projectId: widget.projectId,
            startDate: ref.read(todayProvider),
            advanceMode: AdvanceMode.fromStorage(advance),
          );
      navigator.pop();
      unawaited(router.push(routineEditLocation(routine.id)));
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error(
            'routines',
            'Creating a routine failed',
            error: error,
            stackTrace: stack,
          );
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          controller: _name,
          label: l10n.routineNameLabel,
          hint: l10n.routineNameHint,
          autofocus: true,
          errorText: _showError && _name.text.trim().isEmpty
              ? l10n.routineNameRequired
              : null,
          textInputAction: TextInputAction.done,
          onChanged: (_) {
            if (_showError) setState(() {});
          },
          onSubmitted: (_) => unawaited(_create()),
        ),
        SizedBox(height: tokens.space.md),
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
        SizedBox(height: tokens.space.lg),
        AppButton(
          label: l10n.routineCreate,
          expand: true,
          onPressed: _busy ? null : () => unawaited(_create()),
        ),
      ],
    );
  }
}

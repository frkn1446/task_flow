import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/data/routine_from_payload.dart';
import 'package:task_flow/features/routines/domain/routine_payload.dart';
import 'package:task_flow/features/routines/domain/routine_template.dart';
import 'package:task_flow/features/routines/presentation/form/routine_edit_screen.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/routines/presentation/templates/builtin_templates.dart';
import 'package:task_flow/features/tasks/presentation/task_sheets.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Opens the sheet that adds a routine from a template: the five ready-made
/// ones and the person's own (ROADMAP 1.5.9). The new routine starts today
/// and its edit page opens.
Future<void> showRoutineTemplateSheet(BuildContext context) =>
    showAppBottomSheet<void>(
      context,
      title: AppLocalizations.of(context).routineTemplatesTitle,
      builder: (_) => const _TemplateList(),
    );

class _TemplateList extends ConsumerWidget {
  const new();

  Future<void> _use(
    BuildContext context,
    WidgetRef ref,
    Template template,
  ) async {
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);
    try {
      final routine = await createRoutineFromPayload(
        ref.read(routineRepositoryProvider),
        RoutinePayload.fromJson(template.payload),
        startDate: ref.read(todayProvider),
      );
      navigator.pop();
      unawaited(router.push(routineEditLocation(routine.id)));
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error(
            'routines',
            'Using template ${template.id} failed',
            error: error,
            stackTrace: stack,
          );
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Template template,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.routineTemplateDeleteTitle,
      message: template.name,
      confirmLabel: l10n.routineTemplateDelete,
      destructive: true,
    );
    if (!confirmed) return;
    try {
      await ref.read(templateRepositoryProvider).delete(template.id);
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error(
            'routines',
            'Deleting template ${template.id} failed',
            error: error,
            stackTrace: stack,
          );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final builtin = builtinRoutineTemplates(l10n);
    final own = [
      for (final t
          in ref.watch(userTemplatesProvider).value ?? const <Template>[])
        if (t.kind == TemplateKind.routine) t,
    ];

    Widget row(Template template, {required bool deletable}) {
      final steps = (template.payload['steps'] as List?)?.length ?? 0;
      return Row(
        children: [
          Expanded(
            child: SheetRow(
              label: steps == 0
                  ? template.name
                  : '${template.name} · ${l10n.routineTemplateSteps(steps)}',
              onTap: () => unawaited(_use(context, ref, template)),
            ),
          ),
          if (deletable)
            AppChip(
              l10n.routineTemplateDelete,
              onTap: () => unawaited(_delete(context, ref, template)),
            ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(l10n.routineTemplatesBuiltin),
        for (final t in builtin) row(t, deletable: false),
        if (own.isNotEmpty) ...[
          SizedBox(height: tokens.space.sm),
          SectionHeader(l10n.routineTemplatesYours),
          for (final t in own) row(t, deletable: true),
        ],
      ],
    );
  }
}

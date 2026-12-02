import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_sheets.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Lets the person pick a project (archived ones are left out). With
/// [withInbox] the Inbox is offered first and comes back as a
/// [SheetChoice] holding `null`. A dismissed sheet gives no result.
Future<SheetChoice<Project>?> showProjectPickerSheet(
  BuildContext context, {
  required String title,
  bool withInbox = false,
}) => showAppBottomSheet<SheetChoice<Project>>(
  context,
  title: title,
  builder: (_) => _ProjectPicker(withInbox: withInbox),
);

class _ProjectPicker extends ConsumerWidget {
  const new({required this.withInbox});

  final bool withInbox;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final projects = [
      for (final p in ref.watch(projectsProvider).value ?? const <Project>[])
        if (p.status != ProjectStatus.archived) p,
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (withInbox)
          SheetRow(
            label: l10n.inboxTitle,
            onTap: () =>
                Navigator.of(context).pop(const SheetChoice<Project>(null)),
          ),
        if (projects.isEmpty && !withInbox)
          Padding(
            padding: EdgeInsets.all(tokens.space.pageGutter),
            child: Text(l10n.inboxMoveEmpty, style: tokens.typography.meta),
          ),
        for (final project in projects)
          SheetRow(
            label: project.emoji == null
                ? project.name
                : '${project.emoji} ${project.name}',
            onTap: () => Navigator.of(context).pop(SheetChoice(project)),
          ),
        SizedBox(height: tokens.space.md),
      ],
    );
  }
}

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/engines/plan_import/plan_import.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/import/domain/import_target.dart';
import 'package:task_flow/features/import/presentation/import_preview.dart';
import 'package:task_flow/features/import/presentation/import_providers.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The bulk paste page (ROADMAP 1.4.4–1.4.7): paste an indented plan, see
/// what it will create, then confirm. [projectId] preselects a project or
/// pool to add to (the "Toplu ekle" of a project).
class BulkImportScreen extends ConsumerStatefulWidget {
  const new({this.projectId, super.key});

  final String? projectId;

  @override
  ConsumerState<BulkImportScreen> createState() => _BulkImportScreenState();
}

class _BulkImportScreenState extends ConsumerState<BulkImportScreen> {
  final _text = TextEditingController();
  late ImportTarget _target = widget.projectId == null
      ? const ImportByHeadings()
      : ImportToProject(widget.projectId!);
  PlanImport _plan = parsePlan('');
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _reparse() => setState(() => _plan = parsePlan(_text.text));

  Future<void> _copyPrompt() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    await Clipboard.setData(ClipboardData(text: l10n.importPrompt));
    messenger?.showSnackBar(SnackBar(content: Text(l10n.importPromptCopied)));
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final pasted = data?.text;
    if (pasted == null || pasted.isEmpty || !mounted) return;
    _text.text = pasted;
    _reparse();
  }

  Future<void> _confirm() async {
    if (_saving || _plan.isEmpty) return;
    setState(() => _saving = true);
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    final undo = ref.read(undoSnackbarServiceProvider);
    try {
      final summary = await ref
          .read(planImporterProvider)
          .apply(_plan, _target);
      router.pop();
      unawaited(undo.show(l10n.importDone(summary.tasks)));
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error(
            'import',
            'Importing the plan failed',
            error: error,
            stackTrace: stack,
          );
      if (mounted) setState(() => _saving = false);
    }
  }

  bool _isSelected(ImportTarget target) => switch ((target, _target)) {
    (ImportByHeadings(), ImportByHeadings()) => true,
    (ImportToInbox(), ImportToInbox()) => true,
    (
      ImportToProject(projectId: final a),
      ImportToProject(projectId: final b),
    ) =>
      a == b,
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final projects = [
      for (final p in ref.watch(projectsProvider).value ?? const <Project>[])
        if (p.status != ProjectStatus.archived) p,
    ];
    final targets = <(String, ImportTarget)>[
      (l10n.importTargetHeadings, const ImportByHeadings()),
      (l10n.importTargetInbox, const ImportToInbox()),
      for (final p in projects) (p.name, ImportToProject(p.id)),
    ];

    return Scaffold(
      backgroundColor: tokens.colors.background,
      body: SafeArea(
        bottom: false,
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
                      l10n.importTitle,
                      style: tokens.typography.heading,
                    ),
                  ),
                  AppButton(
                    label: l10n.importConfirm,
                    small: true,
                    onPressed: _plan.isEmpty || _saving
                        ? null
                        : () => unawaited(_confirm()),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  tokens.space.pageGutter,
                  tokens.space.xs,
                  tokens.space.pageGutter,
                  tokens.space.xxl * 3,
                ),
                children: [
                  Wrap(
                    spacing: tokens.space.xs,
                    runSpacing: tokens.space.xxs,
                    children: [
                      AppButton(
                        label: l10n.importCopyPrompt,
                        kind: ButtonKind.soft,
                        small: true,
                        icon: AppIcons.sparkle,
                        onPressed: () => unawaited(_copyPrompt()),
                      ),
                      AppButton(
                        label: l10n.importPasteFromClipboard,
                        kind: ButtonKind.soft,
                        small: true,
                        onPressed: () => unawaited(_paste()),
                      ),
                    ],
                  ),
                  SizedBox(height: tokens.space.md),
                  AppTextField(
                    controller: _text,
                    label: l10n.importPasteLabel,
                    hint: l10n.importPasteHint,
                    maxLines: 10,
                    textCapitalization: TextCapitalization.none,
                    onChanged: (_) => _reparse(),
                  ),
                  SizedBox(height: tokens.space.md),
                  Semantics(
                    container: true,
                    label: l10n.importTargetLabel,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.importTargetLabel,
                          style: tokens.typography.caption,
                        ),
                        SizedBox(height: tokens.space.xxs),
                        Wrap(
                          spacing: tokens.space.xs,
                          runSpacing: tokens.space.xxs,
                          children: [
                            for (final (label, target) in targets)
                              AppChip(
                                label,
                                accent: _isSelected(target),
                                onTap: () => setState(() => _target = target),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: tokens.space.lg),
                  SectionHeader(l10n.importPreviewTitle),
                  ImportPreview(plan: _plan, target: _target),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

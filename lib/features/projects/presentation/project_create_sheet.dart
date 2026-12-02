import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/routines/domain/routine_template.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/routines/presentation/templates/project_template_actions.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Opens the "Yeni proje" sheet: only the name is required; everything else
/// gets its default (ROADMAP 1.1.2). Returns the created project, or `null`
/// when dismissed.
Future<Project?> showProjectCreateSheet(BuildContext context) =>
    showAppBottomSheet<Project>(
      context,
      title: AppLocalizations.of(context).projectCreateTitle,
      builder: (context) => const ProjectCreateForm(),
    );

/// The content of the create sheet: name, type and (for pools) pick mode.
class ProjectCreateForm extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ProjectCreateForm> createState() => _ProjectCreateFormState();
}

class _ProjectCreateFormState extends ConsumerState<ProjectCreateForm> {
  final _name = TextEditingController();
  ProjectType _type = ProjectType.sequential;
  PoolPick _pick = PoolPick.next;

  /// A saved project template to start from, if one was chosen.
  Template? _template;
  bool _showError = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_saving) return;
    if (_name.text.trim().isEmpty) {
      setState(() => _showError = true);
      return;
    }
    setState(() => _saving = true);
    try {
      final template = _template;
      final project = template == null
          ? await ref
                .read(projectRepositoryProvider)
                .create(name: _name.text, type: _type, poolPick: _pick)
          : await createProjectFromTemplate(ref, template, name: _name.text);
      if (mounted) Navigator.of(context).pop(project);
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error(
            'projects',
            'Creating a project failed',
            error: error,
            stackTrace: stack,
          );
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final gap = SizedBox(height: tokens.space.md);
    final templates = [
      for (final t
          in ref.watch(userTemplatesProvider).value ?? const <Template>[])
        if (t.kind == TemplateKind.project) t,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: _name,
          label: l10n.projectNameLabel,
          hint: l10n.projectNameHint,
          autofocus: true,
          textInputAction: TextInputAction.done,
          errorText: _showError && _name.text.trim().isEmpty
              ? l10n.projectNameRequired
              : null,
          onChanged: (_) {
            if (_showError) setState(() {});
          },
          onSubmitted: (_) => _create(),
        ),
        if (templates.isNotEmpty) ...[
          gap,
          ChoiceRow<Template?>(
            label: l10n.projectCreateFromTemplate,
            choices: [
              Choice(null, l10n.projectCreateNoTemplate),
              for (final t in templates) Choice(t, t.name),
            ],
            selected: _template,
            onChanged: (t) => setState(() {
              _template = t;
              if (t != null && _name.text.trim().isEmpty) _name.text = t.name;
            }),
          ),
        ],
        gap,
        ChoiceRow<ProjectType>(
          label: l10n.projectTypeLabel,
          choices: [
            for (final type in ProjectType.values)
              Choice(type, l10n.typeTitle(type)),
          ],
          selected: _type,
          onChanged: (type) => setState(() => _type = type),
        ),
        if (_type == ProjectType.pool) ...[
          gap,
          ChoiceRow<PoolPick>(
            label: l10n.projectPoolPickLabel,
            choices: [
              for (final pick in PoolPick.values)
                Choice(pick, l10n.pickTitle(pick)),
            ],
            selected: _pick,
            onChanged: (pick) => setState(() => _pick = pick),
          ),
        ],
        gap,
        AppButton(
          label: l10n.projectCreateAction,
          expand: true,
          onPressed: _saving ? null : _create,
        ),
      ],
    );
  }
}

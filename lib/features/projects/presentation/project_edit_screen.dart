import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/projects/presentation/project_providers.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachments_section.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The edit page of one project (ROADMAP 1.1.3): every field, status and
/// archive, delete to the trash with undo (1.1.6). Reached from the Projeler
/// tab; the pace-target fields are stored here and computed in Faz 2.
class ProjectEditScreen extends ConsumerStatefulWidget {
  const new({required this.projectId, super.key});

  final String projectId;

  @override
  ConsumerState<ProjectEditScreen> createState() => _ProjectEditScreenState();
}

class _ProjectEditScreenState extends ConsumerState<ProjectEditScreen> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _category = TextEditingController();
  final _emoji = TextEditingController();
  final _targetUnit = TextEditingController();
  final _targetTotal = TextEditingController();

  /// The project as loaded; the fields below are the edited copy.
  Project? _loaded;
  late ProjectType _type;
  late ProjectStatus _status;
  late PoolPick _pick;
  int? _color;
  LogicalDate? _deadline;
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
    for (final c in [
      _name,
      _description,
      _category,
      _emoji,
      _targetUnit,
      _targetTotal,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final project = await ref
        .read(projectRepositoryProvider)
        .get(widget.projectId);
    if (!mounted) return;
    setState(() {
      if (project == null) {
        _missing = true;
        return;
      }
      _loaded = project;
      _name.text = project.name;
      _description.text = project.description ?? '';
      _category.text = project.category ?? '';
      _emoji.text = project.emoji ?? '';
      _targetUnit.text = project.targetUnit ?? '';
      _targetTotal.text = project.targetTotal == null
          ? ''
          : _formatAmount(project.targetTotal!);
      _type = project.type;
      _status = project.status;
      _pick = project.poolPick ?? PoolPick.next;
      _color = project.color;
      _deadline = project.deadline;
    });
  }

  static String _formatAmount(double value) =>
      value == value.roundToDouble() ? '${value.round()}' : '$value';

  /// `null` for an empty field, `double.nan` for unusable text.
  double? _parseTotal() {
    final text = _targetTotal.text.trim().replaceAll(',', '.');
    if (text.isEmpty) return null;
    final value = double.tryParse(text);
    return value == null || value < 0 ? double.nan : value;
  }

  bool get _nameMissing => _name.text.trim().isEmpty;

  bool get _totalInvalid => _parseTotal()?.isNaN ?? false;

  Future<void> _guard(String what, Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error('projects', what, error: error, stackTrace: stack);
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (_nameMissing || _totalInvalid) {
      setState(() => _showErrors = true);
      return;
    }
    final project = _loaded!;
    final updated = project.copyWith(
      name: _name.text,
      description: _description.text,
      category: _category.text,
      emoji: _emoji.text,
      targetUnit: _targetUnit.text,
      targetTotal: _parseTotal(),
      type: _type,
      status: _status,
      poolPick: _type == ProjectType.pool ? _pick : null,
      color: _color,
      deadline: _deadline,
    );
    await _guard('Saving project ${project.id} failed', () async {
      await ref.read(projectRepositoryProvider).update(updated);
      if (mounted) context.closeScreen();
    });
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.projectDeleteConfirmTitle,
      message: l10n.projectDeleteConfirmMessage,
      confirmLabel: l10n.projectDelete,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final id = widget.projectId;
    final work = ref.read(workServiceProvider);
    final undo = ref.read(undoSnackbarServiceProvider);
    await _guard('Deleting project $id failed', () async {
      final change = await work.deleteProject(id);
      if (mounted) context.closeScreen();
      await undo.show(l10n.projectDeleted, onUndo: change.undo);
    });
  }

  Future<void> _pickDeadline() async {
    final result = await showAppDatePicker(
      context,
      today: ref.read(todayProvider),
      initial: _deadline,
    );
    if (result != null && mounted) setState(() => _deadline = result.date);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);

    final Widget body;
    if (_missing) {
      body = EmptyState(title: l10n.projectNotFound);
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
                      l10n.projectEditTitle,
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

    return ListView(
      padding: EdgeInsets.fromLTRB(
        tokens.space.pageGutter,
        tokens.space.xs,
        tokens.space.pageGutter,
        tokens.space.xxl,
      ),
      children: [
        AppTextField(
          controller: _name,
          label: l10n.projectNameLabel,
          hint: l10n.projectNameHint,
          errorText: _showErrors && _nameMissing
              ? l10n.projectNameRequired
              : null,
          onChanged: (_) {
            if (_showErrors) setState(() {});
          },
        ),
        gap,
        AppTextField(
          controller: _description,
          label: l10n.projectDescriptionLabel,
          maxLines: 5,
        ),
        gap,
        AppTextField(controller: _category, label: l10n.projectCategoryLabel),
        gap,
        ColorSwatchRow(
          label: l10n.projectColorLabel,
          selected: _color,
          colorLabel: l10n.projectColorOption,
          onChanged: (index) => setState(() => _color = index),
        ),
        gap,
        AppTextField(
          controller: _emoji,
          label: l10n.projectEmojiLabel,
          textCapitalization: TextCapitalization.none,
        ),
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
        ChoiceRow<ProjectStatus>(
          label: l10n.projectStatusLabel,
          choices: [
            for (final status in ProjectStatus.values)
              Choice(status, l10n.statusTitle(status)),
          ],
          selected: _status,
          onChanged: (status) => setState(() => _status = status),
        ),
        gap,
        _DeadlineRow(
          label: l10n.projectDeadlineLabel,
          value: _deadline == null
              ? l10n.projectDeadlineNone
              : l10n.shortDate(_deadline!),
          onTap: _pickDeadline,
        ),
        gap,
        SectionHeader(l10n.projectTargetTitle),
        AppTextField(
          controller: _targetUnit,
          label: l10n.projectTargetUnitLabel,
          textCapitalization: TextCapitalization.none,
        ),
        SizedBox(height: tokens.space.sm),
        AppTextField(
          controller: _targetTotal,
          label: l10n.projectTargetTotalLabel,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          errorText: _showErrors && _totalInvalid
              ? l10n.projectTargetInvalid
              : null,
        ),
        gap,
        SectionHeader(l10n.fieldAttachments),
        AttachmentsSection(
          ownerType: AttachmentOwnerType.project,
          ownerId: widget.projectId,
        ),
        SizedBox(height: tokens.space.lg),
        AppButton(
          label: l10n.projectSave,
          expand: true,
          onPressed: _busy ? null : _save,
        ),
        SizedBox(height: tokens.space.sm),
        AppButton(
          label: l10n.projectDelete,
          kind: ButtonKind.danger,
          expand: true,
          onPressed: _busy ? null : _delete,
        ),
      ],
    );
  }
}

/// A tappable row showing the chosen deadline.
class _DeadlineRow extends StatelessWidget {
  const new({required this.label, required this.value, required this.onTap});

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Tappable(
      onTap: onTap,
      semanticLabel: '$label: $value',
      minSize: 1,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: tokens.space.xxs),
              child: Text(label, style: tokens.typography.caption),
            ),
            Container(
              constraints: BoxConstraints(minHeight: tokens.space.minTouch),
              padding: EdgeInsets.symmetric(horizontal: tokens.space.sm),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: tokens.colors.surfaceMuted,
                borderRadius: BorderRadius.circular(tokens.radii.control),
              ),
              child: Text(value, style: tokens.typography.body),
            ),
          ],
        ),
      ),
    );
  }
}

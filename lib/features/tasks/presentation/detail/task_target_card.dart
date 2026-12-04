import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/pace/domain/progress_log.dart';
import 'package:task_flow/features/pace/presentation/pace_widgets.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/detail/task_field_cards.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The pace target of a task (DNT-29): unit and total, the pace line and
/// the "İlerleme ekle" button once it has a deadline.
class TargetCard extends ConsumerStatefulWidget {
  const new({
    required this.task,
    required this.onSave,
    required this.onClear,
    super.key,
  });

  final Task task;

  /// Called with a valid unit and total.
  final void Function(String unit, double total) onSave;
  final VoidCallback onClear;

  @override
  ConsumerState<TargetCard> createState() => _TargetCardState();
}

class _TargetCardState extends ConsumerState<TargetCard> {
  late final _unit = TextEditingController(text: widget.task.targetUnit ?? '');
  late final _total = TextEditingController(
    text: widget.task.targetTotal == null
        ? ''
        : amountText(widget.task.targetTotal!),
  );
  bool _invalid = false;

  @override
  void dispose() {
    _unit.dispose();
    _total.dispose();
    super.dispose();
  }

  void _commit() {
    final unit = _unit.text.trim();
    final total = double.tryParse(_total.text.trim().replaceAll(',', '.'));
    final ok = unit.isNotEmpty && total != null && total > 0;
    setState(() => _invalid = !ok);
    if (ok) widget.onSave(unit, total);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final task = widget.task;
    return FieldCard(
      title: l10n.fieldTarget,
      onClear: widget.onClear,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: tokens.space.xs,
            runSpacing: tokens.space.xs,
            children: [
              for (final unit in paceUnits)
                AppChip(
                  unit,
                  accent: _unit.text.trim() == unit,
                  onTap: () => setState(() => _unit.text = unit),
                ),
            ],
          ),
          SizedBox(height: tokens.space.xs),
          AppTextField(
            controller: _unit,
            label: l10n.projectTargetUnitLabel,
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: tokens.space.xs),
          AppTextField(
            controller: _total,
            label: l10n.projectTargetTotalLabel,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            errorText: _invalid ? l10n.projectTargetInvalid : null,
          ),
          SizedBox(height: tokens.space.xs),
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              label: l10n.projectSave,
              small: true,
              kind: ButtonKind.soft,
              onPressed: _commit,
            ),
          ),
          if (task.targetTotal != null && task.deadline == null)
            Padding(
              padding: EdgeInsets.only(top: tokens.space.xs),
              child: Text(
                l10n.taskTargetNoDeadline,
                style: tokens.typography.meta,
              ),
            ),
          if (task.targetTotal != null)
            TaskPaceLine(task: task, withActions: true),
        ],
      ),
    );
  }
}

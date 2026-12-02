import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/presentation/run/workout_format.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// What the set sheet returns: the numbers of the set, or a request to
/// remove the set ([remove]).
class WorkoutSetEntry {
  const new({this.reps = 0, this.weight, this.remove = false});

  final int reps;
  final double? weight;
  final bool remove;
}

/// Asks for the reps and weight of set [number]. [initialReps] and
/// [initialWeight] fill the fields (the set's own numbers, last time's or
/// the target). [canRemove] shows the remove button (the set is recorded).
Future<WorkoutSetEntry?> showWorkoutSetSheet(
  BuildContext context, {
  required int number,
  int? initialReps,
  double? initialWeight,
  bool canRemove = false,
}) => showAppBottomSheet<WorkoutSetEntry>(
  context,
  title: AppLocalizations.of(context).workoutSetName(number),
  builder: (_) => _SetForm(
    initialReps: initialReps,
    initialWeight: initialWeight,
    canRemove: canRemove,
  ),
);

class _SetForm extends StatefulWidget {
  const new({required this.canRemove, this.initialReps, this.initialWeight});

  final int? initialReps;
  final double? initialWeight;
  final bool canRemove;

  @override
  State<_SetForm> createState() => _SetFormState();
}

class _SetFormState extends State<_SetForm> {
  late final _reps = TextEditingController(
    text: widget.initialReps == null ? '' : '${widget.initialReps}',
  );
  late final _weight = TextEditingController(
    text: widget.initialWeight == null
        ? ''
        : formatWeight(widget.initialWeight!),
  );
  bool _showErrors = false;

  @override
  void dispose() {
    _reps.dispose();
    _weight.dispose();
    super.dispose();
  }

  int? get _repsValue {
    final value = int.tryParse(_reps.text.trim());
    return value == null || value < 1 ? null : value;
  }

  bool get _weightInvalid => parseWeight(_weight.text)?.isNaN ?? false;

  void _save() {
    final reps = _repsValue;
    if (reps == null || _weightInvalid) {
      setState(() => _showErrors = true);
      return;
    }
    Navigator.of(context)
        .pop(WorkoutSetEntry(reps: reps, weight: parseWeight(_weight.text)));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppTextField(
          controller: _reps,
          label: l10n.routineStepRepsLabel,
          autofocus: true,
          keyboardType: TextInputType.number,
          errorText: _showErrors && _repsValue == null
              ? l10n.workoutRepsRequired
              : null,
        ),
        SizedBox(height: tokens.space.sm),
        AppTextField(
          controller: _weight,
          label: l10n.routineStepWeightLabel,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          errorText: _showErrors && _weightInvalid
              ? l10n.routineStepNumberInvalid
              : null,
          onSubmitted: (_) => _save(),
        ),
        SizedBox(height: tokens.space.lg),
        AppButton(label: l10n.routineStepSave, expand: true, onPressed: _save),
        if (widget.canRemove) ...[
          SizedBox(height: tokens.space.sm),
          AppButton(
            label: l10n.workoutRemoveSet,
            kind: ButtonKind.danger,
            expand: true,
            onPressed: () =>
                Navigator.of(context).pop(const WorkoutSetEntry(remove: true)),
          ),
        ],
      ],
    );
  }
}

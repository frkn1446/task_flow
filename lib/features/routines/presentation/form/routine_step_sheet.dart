import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/routines/domain/routine.dart';
import 'package:task_flow/features/routines/domain/routine_step.dart';
import 'package:task_flow/features/routines/presentation/routine_labels.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/features/routines/presentation/run/workout_history_sheet.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachments_section.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Opens the sheet that adds a step to [routineId], or edits [step].
Future<void> showRoutineStepSheet(
  BuildContext context, {
  required String routineId,
  required RoutineKind kind,
  RoutineStep? step,
  int? initialMask,
}) {
  final l10n = AppLocalizations.of(context);
  return showAppBottomSheet<void>(
    context,
    title: step == null ? l10n.routineStepAdd : l10n.routineStepEdit,
    builder: (_) => _StepForm(
      routineId: routineId,
      kind: kind,
      step: step,
      initialMask: initialMask,
    ),
  );
}

class _StepForm extends ConsumerStatefulWidget {
  const new({
    required this.routineId,
    required this.kind,
    this.step,
    this.initialMask,
  });

  final String routineId;
  final RoutineKind kind;
  final RoutineStep? step;

  /// Weekdays preselected for a new exercise (the day it is added from).
  final int? initialMask;

  @override
  ConsumerState<_StepForm> createState() => _StepFormState();
}

class _StepFormState extends ConsumerState<_StepForm> {
  late final _title = TextEditingController(text: widget.step?.title ?? '');
  late final _minutes = TextEditingController(
    text: widget.step?.durationSec == null
        ? ''
        : _formatMinutes(widget.step!.durationSec! / 60),
  );
  late final _sets = TextEditingController(text: '${widget.step?.sets ?? ''}');
  late final _reps = TextEditingController(text: '${widget.step?.reps ?? ''}');
  late final _weight = TextEditingController(
    text: widget.step?.weight == null
        ? ''
        : _formatMinutes(widget.step!.weight!),
  );
  late final _rest = TextEditingController(
    text: '${widget.step?.restSec ?? ''}',
  );
  late int _mask =
      widget.step?.weekdayMask ?? widget.initialMask ?? allWeekdaysMask;
  bool _showErrors = false;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_title, _minutes, _sets, _reps, _weight, _rest]) {
      c.dispose();
    }
    super.dispose();
  }

  static String _formatMinutes(double value) =>
      value == value.roundToDouble() ? '${value.round()}' : '$value';

  /// `null` for an empty field, `double.nan` for unusable text.
  static double? _decimal(TextEditingController c) {
    final text = c.text.trim().replaceAll(',', '.');
    if (text.isEmpty) return null;
    final value = double.tryParse(text);
    return value == null || value <= 0 ? double.nan : value;
  }

  bool get _titleMissing => _title.text.trim().isEmpty;

  bool get _numbersInvalid => [
    _minutes,
    _sets,
    _reps,
    _weight,
    _rest,
  ].any((c) => _decimal(c)?.isNaN ?? false);

  Future<void> _save() async {
    if (_titleMissing || _numbersInvalid || _mask == 0) {
      setState(() => _showErrors = true);
      return;
    }
    final workout = widget.kind == RoutineKind.workout;
    final minutes = _decimal(_minutes);
    final sets = _decimal(_sets)?.round();
    final reps = _decimal(_reps)?.round();
    final rest = _decimal(_rest)?.round();
    final weight = _decimal(_weight);
    final repo = ref.read(routineRepositoryProvider);
    final existing = widget.step;
    setState(() => _busy = true);
    try {
      final durationSec = minutes == null ? null : (minutes * 60).round();
      if (existing == null) {
        await repo.addStep(
          widget.routineId,
          title: _title.text,
          durationSec: durationSec,
          weekdayMask: workout ? _mask : allWeekdaysMask,
          sets: workout ? sets : null,
          reps: workout ? reps : null,
          weight: workout ? weight : null,
          restSec: workout ? rest : null,
        );
      } else {
        await repo.updateStep(
          existing.copyWith(
            title: _title.text,
            durationSec: durationSec,
            weekdayMask: workout ? _mask : existing.weekdayMask,
            sets: workout ? sets : existing.sets,
            reps: workout ? reps : existing.reps,
            weight: workout ? weight : existing.weight,
            restSec: workout ? rest : existing.restSec,
          ),
        );
      }
      if (mounted) Navigator.of(context).pop();
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error(
            'routines',
            'Saving a step failed',
            error: error,
            stackTrace: stack,
          );
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final step = widget.step!;
    setState(() => _busy = true);
    try {
      await ref.read(routineRepositoryProvider).deleteStep(step.id);
      if (mounted) Navigator.of(context).pop();
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error(
            'routines',
            'Deleting a step failed',
            error: error,
            stackTrace: stack,
          );
      if (mounted) setState(() => _busy = false);
    }
  }

  AppTextField _number(
    TextEditingController controller,
    String label, {
    bool decimal = false,
  }) => AppTextField(
    controller: controller,
    label: label,
    keyboardType: TextInputType.numberWithOptions(decimal: decimal),
    errorText: _showErrors && (_decimal(controller)?.isNaN ?? false)
        ? AppLocalizations.of(context).routineStepNumberInvalid
        : null,
  );

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final workout = widget.kind == RoutineKind.workout;
    final gap = SizedBox(height: tokens.space.sm);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          controller: _title,
          label: l10n.routineStepTitleLabel,
          autofocus: widget.step == null,
          errorText: _showErrors && _titleMissing
              ? l10n.routineNameRequired
              : null,
          onChanged: (_) {
            if (_showErrors) setState(() {});
          },
        ),
        gap,
        _number(_minutes, l10n.routineStepDurationLabel, decimal: true),
        if (workout) ...[
          gap,
          _number(_sets, l10n.routineStepSetsLabel),
          gap,
          _number(_reps, l10n.routineStepRepsLabel),
          gap,
          _number(_weight, l10n.routineStepWeightLabel, decimal: true),
          gap,
          _number(_rest, l10n.routineStepRestLabel),
          gap,
          Text(l10n.routineStepDaysLabel, style: tokens.typography.caption),
          SizedBox(height: tokens.space.xxs),
          Wrap(
            spacing: tokens.space.xs,
            children: [
              for (var day = 1; day <= 7; day++)
                AppChip(
                  l10n.weekdayName(day),
                  accent: _mask & (1 << (day - 1)) != 0,
                  onTap: () => setState(() => _mask ^= 1 << (day - 1)),
                ),
            ],
          ),
        ],
        if (workout && widget.step != null) ...[
          gap,
          AppButton(
            label: l10n.workoutHistory,
            kind: ButtonKind.soft,
            expand: true,
            onPressed: () => unawaited(
              showWorkoutHistorySheet(
                context,
                stepId: widget.step!.id,
                name: widget.step!.title,
              ),
            ),
          ),
        ],
        if (widget.step != null) ...[
          gap,
          SectionHeader(l10n.fieldAttachments),
          AttachmentsSection(
            ownerType: AttachmentOwnerType.routineStep,
            ownerId: widget.step!.id,
          ),
        ],
        SizedBox(height: tokens.space.md),
        AppButton(
          label: l10n.routineStepSave,
          expand: true,
          onPressed: _busy ? null : () => unawaited(_save()),
        ),
        if (widget.step != null) ...[
          gap,
          AppButton(
            label: l10n.routineStepDelete,
            kind: ButtonKind.danger,
            expand: true,
            onPressed: _busy ? null : () => unawaited(_delete()),
          ),
        ],
      ],
    );
  }
}

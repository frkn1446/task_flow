import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/routines/data/routine_pause_repository.dart';
import 'package:task_flow/features/routines/presentation/form/routine_form_parts.dart';
import 'package:task_flow/features/routines/presentation/routine_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Opens the sheet that pauses one routine or all of them, forward or up to
/// seven days back (ROADMAP 1.5.7). [routineId] preselects one routine.
Future<void> showRoutinePauseSheet(BuildContext context, {String? routineId}) =>
    showAppBottomSheet<void>(
      context,
      title: AppLocalizations.of(context).routinePauseTitle,
      builder: (_) => _PauseForm(routineId: routineId),
    );

class _PauseForm extends ConsumerStatefulWidget {
  const new({this.routineId});

  final String? routineId;

  @override
  ConsumerState<_PauseForm> createState() => _PauseFormState();
}

class _PauseFormState extends ConsumerState<_PauseForm> {
  final _note = TextEditingController();
  late LogicalDate _start = ref.read(todayProvider);
  late LogicalDate _end = _start;
  late String? _routineId = widget.routineId;
  late bool _single = widget.routineId != null;
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool get _tooFarBack =>
      _start.isBefore(ref.read(todayProvider).addDays(-maxPauseBackDays));

  bool get _endBeforeStart => _end.isBefore(_start);

  bool get _needsRoutine => _single && _routineId == null;

  bool get _valid => !_tooFarBack && !_endBeforeStart && !_needsRoutine;

  Future<void> _pick({required bool end}) async {
    final result = await showAppDatePicker(
      context,
      today: ref.read(todayProvider),
      initial: end ? _end : _start,
    );
    final date = result?.date;
    if (date == null || !mounted) return;
    setState(() {
      if (end) {
        _end = date;
      } else {
        _start = date;
        if (_end.isBefore(date)) _end = date;
      }
    });
  }

  Future<void> _confirm() async {
    if (!_valid) return;
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    try {
      final service = ref.read(routinePauseServiceProvider);
      final undoBar = ref.read(undoSnackbarServiceProvider);
      final message = AppLocalizations.of(context).routinePauseDone;
      final result = await service.pause(
        startDate: _start,
        endDate: _end,
        today: ref.read(todayProvider),
        routineId: _single ? _routineId : null,
        note: _note.text,
      );
      navigator.pop();
      unawaited(undoBar.show(message, onUndo: () => service.undo(result)));
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error(
            'routines',
            'Pausing routines failed',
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
    final routines = ref.watch(routinesProvider).value ?? const [];
    final gap = SizedBox(height: tokens.space.md);
    String dateText(LogicalDate date) => l10n.shortDate(date);
    Widget error(String text) => Padding(
      padding: EdgeInsets.only(top: tokens.space.xxs),
      child: Text(
        text,
        style: tokens.typography.caption.copyWith(color: tokens.colors.danger),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChoiceRow<bool>(
          label: l10n.routinePauseScopeLabel,
          choices: [
            Choice(false, l10n.routinePauseScopeAll),
            Choice(true, l10n.routinePauseScopeOne),
          ],
          selected: _single,
          onChanged: (single) => setState(() => _single = single),
        ),
        if (_single) ...[
          gap,
          Text(l10n.routinePauseRoutineLabel, style: tokens.typography.caption),
          SizedBox(height: tokens.space.xxs),
          Wrap(
            spacing: tokens.space.xs,
            runSpacing: tokens.space.xxs,
            children: [
              for (final routine in routines)
                AppChip(
                  routine.title,
                  accent: routine.id == _routineId,
                  onTap: () => setState(() => _routineId = routine.id),
                ),
            ],
          ),
          if (_needsRoutine) error(l10n.routinePauseNeedRoutine),
        ],
        gap,
        FieldRow(
          label: l10n.routinePauseStart,
          value: dateText(_start),
          onTap: () => unawaited(_pick(end: false)),
        ),
        if (_tooFarBack) error(l10n.routinePauseTooFarBack),
        gap,
        FieldRow(
          label: l10n.routinePauseEnd,
          value: dateText(_end),
          onTap: () => unawaited(_pick(end: true)),
        ),
        if (_endBeforeStart) error(l10n.routinePauseEndBeforeStart),
        SizedBox(height: tokens.space.sm),
        Wrap(
          spacing: tokens.space.xs,
          children: [
            for (final (label, days) in [
              (l10n.routinePausePreset1, 1),
              (l10n.routinePausePreset3, 3),
              (l10n.routinePausePreset7, 7),
            ])
              AppChip(
                label,
                onTap: () => setState(() => _end = _start.addDays(days - 1)),
              ),
          ],
        ),
        gap,
        AppTextField(controller: _note, label: l10n.routinePauseNote),
        SizedBox(height: tokens.space.lg),
        AppButton(
          label: l10n.routinePauseConfirm,
          expand: true,
          onPressed: _busy || !_valid ? null : () => unawaited(_confirm()),
        ),
      ],
    );
  }
}

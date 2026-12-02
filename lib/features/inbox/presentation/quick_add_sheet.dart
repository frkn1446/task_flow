import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/format/duration_format.dart';
import 'package:task_flow/core/format/minutes.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/inbox/presentation/inbox_view.dart';
import 'package:task_flow/features/inbox/presentation/move_to_project_sheet.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/tasks/presentation/task_labels.dart';
import 'package:task_flow/features/tasks/presentation/task_list_settings.dart';
import 'package:task_flow/features/tasks/presentation/task_providers.dart';
import 'package:task_flow/features/tasks/presentation/task_sheets.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Opens the quick-add sheet (DESIGN §3.10): one line of text and a row of
/// chips. The task goes to the Inbox unless a project is picked.
Future<void> showQuickAddSheet(BuildContext context) =>
    showAppBottomSheet<void>(
      context,
      title: AppLocalizations.of(context).quickAddTitle,
      builder: (_) => const QuickAddForm(),
    );

/// The content of the quick-add sheet.
class QuickAddForm extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<QuickAddForm> createState() => _QuickAddFormState();
}

class _QuickAddFormState extends ConsumerState<QuickAddForm> {
  final _title = TextEditingController();
  int? _minutes;
  Project? _project;
  LogicalDate? _day;
  int? _priority;
  bool _showError = false;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDuration() async {
    final choice = await showDurationSheet(context, current: _minutes);
    if (choice != null) setState(() => _minutes = choice.value);
  }

  Future<void> _pickProject() async {
    final choice = await showProjectPickerSheet(
      context,
      title: AppLocalizations.of(context).quickAddProjectTitle,
      withInbox: true,
    );
    if (choice != null) setState(() => _project = choice.value);
  }

  Future<void> _pickDay() async {
    final today = ref.read(todayProvider);
    final l10n = AppLocalizations.of(context);
    final day = await showAppBottomSheet<LogicalDate>(
      context,
      title: l10n.quickAddDateTitle,
      builder: (sheet) {
        void pick(LogicalDate date) => Navigator.of(sheet).pop(date);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetRow(label: l10n.quickAddDateToday, onTap: () => pick(today)),
            SheetRow(
              label: l10n.postponeTomorrow,
              onTap: () => pick(today.addDays(1)),
            ),
            SheetRow(
              label: l10n.postponeWeekend,
              onTap: () => pick(nextWeekend(today)),
            ),
            SheetRow(
              label: l10n.postponeNextWeek,
              onTap: () => pick(nextMonday(today)),
            ),
            SheetRow(
              label: l10n.postponePick,
              onTap: () async {
                final result = await showAppDatePicker(
                  sheet,
                  today: today,
                  initial: today,
                  allowClear: false,
                );
                if (result?.date != null && sheet.mounted) pick(result!.date!);
              },
            ),
            SizedBox(height: sheet.tokens.space.md),
          ],
        );
      },
    );
    if (day != null) setState(() => _day = day);
  }

  Future<void> _pickPriority() async {
    final system = ref.read(taskListSettingsProvider).prioritySystem;
    final l10n = AppLocalizations.of(context);
    final choice = await showAppBottomSheet<SheetChoice<int>>(
      context,
      title: l10n.quickAddPriorityTitle,
      builder: (sheet) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final level in system.levels)
            SheetRow(
              label: l10n.priorityTitle(system, level),
              onTap: () => Navigator.of(sheet).pop(SheetChoice(level)),
            ),
          SheetRow(
            label: l10n.quickAddPriorityNone,
            onTap: () => Navigator.of(sheet).pop(const SheetChoice<int>(null)),
          ),
          SizedBox(height: sheet.tokens.space.md),
        ],
      ),
    );
    if (choice != null) setState(() => _priority = choice.value);
  }

  /// Adds the task and closes the sheet; [openPage] then shows the task page
  /// ("Daha fazla").
  Future<void> _add({bool openPage = false}) async {
    if (_saving) return;
    if (_title.text.trim().isEmpty) {
      setState(() => _showError = true);
      return;
    }
    setState(() => _saving = true);
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);
    final undo = ref.read(undoSnackbarServiceProvider);
    final repo = ref.read(taskRepositoryProvider);
    try {
      final task = await repo.create(
        title: _title.text,
        projectId: _project?.id,
        estimateMin: _minutes,
        priority: _priority,
        plannedDate: _day,
      );
      navigator.pop();
      if (openPage) {
        unawaited(router.push<void>('/task/${task.id}'));
      } else {
        unawaited(
          undo.show(
            _project == null
                ? l10n.quickAddAddedInbox
                : l10n.quickAddAddedTo(_project!.name),
            onUndo: () => repo.softDelete(task.id),
          ),
        );
      }
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error('inbox', 'Quick add failed', error: error, stackTrace: stack);
      if (mounted) setState(() => _saving = false);
    }
  }

  void _bulk() {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    unawaited(router.push<void>(importLocation()));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final system = ref.watch(taskListSettingsProvider).prioritySystem;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: _title,
          label: l10n.quickAddFieldLabel,
          hint: l10n.quickAddFieldHint,
          autofocus: true,
          textInputAction: TextInputAction.done,
          errorText: _showError && _title.text.trim().isEmpty
              ? l10n.quickAddNameRequired
              : null,
          onChanged: (_) {
            if (_showError) setState(() {});
          },
          onSubmitted: (_) => unawaited(_add()),
        ),
        SizedBox(height: tokens.space.sm),
        Wrap(
          spacing: tokens.space.xs,
          runSpacing: tokens.space.xxs,
          children: [
            AppChip(
              _minutes == null
                  ? l10n.quickAddDuration
                  : formatMinutes(Minutes(_minutes!)),
              accent: _minutes != null,
              onTap: () => unawaited(_pickDuration()),
            ),
            AppChip(
              _project?.name ?? l10n.quickAddProject,
              accent: _project != null,
              onTap: () => unawaited(_pickProject()),
            ),
            AppChip(
              _day == null ? l10n.quickAddDate : l10n.shortDate(_day!),
              accent: _day != null,
              onTap: () => unawaited(_pickDay()),
            ),
            AppChip(
              _priority == null
                  ? l10n.quickAddPriority
                  : l10n.priorityTitle(system, _priority!),
              accent: _priority != null,
              onTap: () => unawaited(_pickPriority()),
            ),
            AppChip(
              l10n.quickAddMore,
              onTap: () => unawaited(_add(openPage: true)),
            ),
          ],
        ),
        SizedBox(height: tokens.space.md),
        Row(
          children: [
            AppButton(
              label: l10n.quickAddBulk,
              kind: ButtonKind.soft,
              onPressed: _bulk,
            ),
            SizedBox(width: tokens.space.xs),
            Expanded(
              child: AppButton(
                label: l10n.quickAddAction,
                expand: true,
                onPressed: _saving ? null : () => unawaited(_add()),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/clock_providers.dart';
import 'package:task_flow/core/engines/timer/timer.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/settings/settings.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/tasks/presentation/detail/task_field_cards.dart';
import 'package:task_flow/features/tasks/presentation/task_sheets.dart';
import 'package:task_flow/features/timer/domain/timer_record.dart';
import 'package:task_flow/features/timer/presentation/timer_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The time records of a task (ROADMAP 1.8.9, ENGINES §8 H8): the finished
/// sessions with their total, a way to add time by hand and to change or
/// delete a record. Hand-made and hand-edited ones are marked.
class TimeRecordsCard extends ConsumerWidget {
  const new({required this.targetType, required this.targetId, super.key});

  final TimerTargetType targetType;
  final String targetId;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final choice = await showDurationSheet(context, allowClear: false);
    final minutes = choice?.value;
    if (minutes == null) return;
    final dayStart = ref.read(settingProvider(AppSettings.dayStart));
    final end = ref.read(clockProvider).now();
    await ref
        .read(timerRepositoryProvider)
        .addManual(
          targetType: targetType,
          targetId: targetId,
          startedAt: end.subtract(Duration(minutes: minutes)),
          endedAt: end,
          dayStartMinutes: dayStart,
        );
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    TimerRecord record,
  ) async {
    final session = record.session;
    final current = (elapsedMs(session, 0) / minuteMs).round();
    final choice = await showDurationSheet(context, current: current);
    final repo = ref.read(timerRepositoryProvider);
    if (choice == null) return;
    final minutes = choice.value;
    if (minutes == null) {
      await repo.remove(record.id);
      return;
    }
    final start = DateTime.fromMillisecondsSinceEpoch(session.startedAt);
    await repo.editBounds(
      record.id,
      startedAt: start,
      endedAt: start.add(Duration(minutes: minutes)),
      dayStartMinutes: ref.read(settingProvider(AppSettings.dayStart)),
    );
  }

  static String _two(int v) => v.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final records =
        ref.watch(targetSessionsProvider(targetType, targetId)).value ??
        const <TimerRecord>[];
    final total = (totalWorkedMs(records, 0) / minuteMs).round();
    return FieldCard(
      title: l10n.timerSessionsTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (records.isEmpty)
            Text(l10n.timerSessionsEmpty, style: tokens.typography.meta)
          else ...[
            Text(
              l10n.timerSessionsTotal(formatMinutes(Minutes(total))),
              style: tokens.typography.bodyStrong,
            ),
            for (final r in records)
              Tappable(
                onTap: () => unawaited(_edit(context, ref, r)),
                semanticLabel: l10n.timerSessionEdit,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: tokens.space.xs),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _label(context, r),
                          style: tokens.typography.body,
                        ),
                      ),
                      if (r.session.manual)
                        AppChip(l10n.timerSessionManual, tonalIndex: 0),
                    ],
                  ),
                ),
              ),
          ],
          SizedBox(height: tokens.space.xs),
          AppButton(
            label: l10n.timerSessionAdd,
            small: true,
            kind: ButtonKind.soft,
            icon: AppIcons.add,
            onPressed: () => unawaited(_add(context, ref)),
          ),
        ],
      ),
    );
  }

  String _label(BuildContext context, TimerRecord r) {
    final start = DateTime.fromMillisecondsSinceEpoch(r.session.startedAt);
    final minutes = (elapsedMs(r.session, 0) / minuteMs).round();
    final time = timeOfDayText(
      AppLocalizations.of(context),
      start.hour * 60 + start.minute,
      clock12: context.clock12,
    );
    return '${start.day}.${_two(start.month)} · '
        '$time · '
        '${formatMinutes(Minutes(minutes))}';
  }
}

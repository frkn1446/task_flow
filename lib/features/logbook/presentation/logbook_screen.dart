import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/logbook/data/logbook_repository.dart';
import 'package:task_flow/features/logbook/presentation/logbook_providers.dart';
import 'package:task_flow/features/today/presentation/today_header.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the history screen.
const logbookLocation = '/logbook';

/// The history (DESIGN §3.13, ROADMAP 1.9.5): what was finished, grouped by
/// day, newest day first.
class LogbookScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final entries = ref.watch(logbookEntriesProvider).value ?? const [];
    final days = <LogicalDate, List<LogbookEntry>>{};
    for (final e in entries) {
      days.putIfAbsent(e.date, () => []).add(e);
    }
    final order = days.keys.toList()..sort((a, b) => b.compareTo(a));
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
                    semanticLabel: l10n.runClose,
                    child: AppIcon(AppIcons.close, color: tokens.colors.text),
                  ),
                  Expanded(
                    child: Text(
                      l10n.logbookTitle,
                      style: tokens.typography.heading,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: entries.isEmpty
                  ? EmptyState(
                      title: l10n.logbookEmptyTitle,
                      message: l10n.logbookEmptyMessage,
                    )
                  : ListView(
                      padding: EdgeInsets.fromLTRB(
                        tokens.space.pageGutter,
                        0,
                        tokens.space.pageGutter,
                        tokens.space.xxl,
                      ),
                      children: [
                        for (final day in order) ...[
                          SectionHeader(
                            todayDateText(l10n, day),
                            count: l10n.logbookDayCount(days[day]!.length),
                          ),
                          for (final e in days[day]!)
                            Tappable(
                              key: ValueKey(
                                '${e.isRoutine ? 'r' : 't'}:${e.id}:'
                                '${e.date.toIso()}',
                              ),
                              onTap: () => unawaited(
                                context.push(
                                  e.isRoutine
                                      ? '/routines/${e.id}'
                                      : '/task/${e.id}',
                                ),
                              ),
                              semanticLabel: e.title,
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: tokens.space.xs,
                                ),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        e.title,
                                        style: tokens.typography.body,
                                      ),
                                      if (e.subtitle != null)
                                        Text(
                                          e.subtitle!,
                                          style: tokens.typography.meta,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

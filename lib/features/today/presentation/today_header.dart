import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/format/duration_format.dart';
import 'package:task_flow/core/format/minutes.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/projects/presentation/project_labels.dart';
import 'package:task_flow/features/search/presentation/search_screen.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// "Çarşamba, 2 Aralık".
String todayDateText(AppLocalizations l10n, LogicalDate date) => l10n
    .todayHeaderDate(l10n.weekdayLong('${date.weekday}'), l10n.shortDate(date));

/// The top strip of the Today screen (ROADMAP 1.7.7, DESIGN §3.1): the
/// logical date, the simple planned total, and the "Şimdi ne yapsam?"
/// button (the suggestion engine comes in phase 3).
class TodayHeader extends StatelessWidget {
  const new({required this.date, required this.plannedMin, super.key});

  final LogicalDate date;

  /// Minutes of the open items that have an estimate.
  final int plannedMin;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.space.pageGutter,
        tokens.space.sm,
        tokens.space.pageGutter,
        tokens.space.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  todayDateText(l10n, date),
                  style: tokens.typography.heading,
                ),
                Text(
                  plannedMin == 0
                      ? l10n.todayPlannedNone
                      : l10n.todayPlanned(formatMinutes(Minutes(plannedMin))),
                  style: tokens.typography.meta,
                ),
              ],
            ),
          ),
          AppIconButton(
            icon: AppIcons.search,
            onPressed: () => unawaited(context.push(searchLocation)),
            semanticLabel: l10n.searchTitle,
            size: 36,
          ),
          SizedBox(width: tokens.space.xxs),
          AppButton(
            label: l10n.todayWhatNow,
            kind: ButtonKind.soft,
            small: true,
            icon: AppIcons.sparkle,
            onPressed: () => unawaited(context.push('/suggest')),
          ),
        ],
      ),
    );
  }
}

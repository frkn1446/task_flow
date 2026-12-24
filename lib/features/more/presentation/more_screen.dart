import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/backup/presentation/backup_screen.dart';
import 'package:task_flow/features/calendar/presentation/calendar_screen.dart';
import 'package:task_flow/features/planning/presentation/plan_screen.dart';
import 'package:task_flow/features/settings/presentation/settings_screen.dart';
import 'package:task_flow/features/stats/presentation/stats_screen.dart';
import 'package:task_flow/features/trash/presentation/trash_screen.dart';
import 'package:task_flow/features/weekly_review/presentation/weekly_screen.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// The Diğer tab (DESIGN §2.1, DNT-34 F1): one line per page.
class MoreScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final pages = [
      (l10n.tabCalendar, AppIcons.calendar, calendarLocation),
      (l10n.planTitle, AppIcons.today, planLocation),
      (l10n.weeklyTitle, AppIcons.check, weeklyLocation),
      (l10n.tabStats, AppIcons.stats, statsLocation),
      (l10n.tabSettings, AppIcons.settings, settingsLocation),
      (l10n.backupTitle, AppIcons.document, backupLocation),
      (l10n.trashTitle, AppIcons.close, trashLocation),
    ];
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.only(bottom: tokens.space.xxl),
        children: [
          PageHeader(l10n.tabMore),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: tokens.space.pageGutter),
            child: AppCard(
              padding: EdgeInsets.symmetric(horizontal: tokens.space.sm),
              child: Column(
                children: [
                  for (final (label, icon, location) in pages)
                    LinkRow(
                      label: label,
                      icon: icon,
                      onTap: () => unawaited(context.push(location)),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

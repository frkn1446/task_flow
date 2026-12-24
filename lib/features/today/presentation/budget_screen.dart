import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/today/presentation/budget_providers.dart';
import 'package:task_flow/features/today/presentation/budget_text.dart';
import 'package:task_flow/features/today/presentation/today_providers.dart';
import 'package:task_flow/features/today/presentation/today_screen.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Hours offered for "today I only have …".
const budgetOverrideChoices = [30, 60, 120, 180, 240, 360, 480];

/// The page behind the time line of Bugün: what is left and when it ends,
/// the limit for today only, and the items behind the total (DNT-34 C5).
class BudgetScreen extends ConsumerWidget {
  const new({super.key});

  Future<void> _pick(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final minutes = await showAppBottomSheet<int>(
      context,
      title: l10n.budgetOnlyToday,
      builder: (sheet) {
        final tokens = sheet.tokens;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            tokens.space.pageGutter,
            0,
            tokens.space.pageGutter,
            tokens.space.lg,
          ),
          child: Wrap(
            spacing: tokens.space.xs,
            runSpacing: tokens.space.xs,
            children: [
              for (final m in budgetOverrideChoices)
                AppChip(
                  formatMinutes(Minutes(m)),
                  onTap: () => Navigator.of(sheet).pop(m),
                ),
            ],
          ),
        );
      },
    );
    if (minutes == null) return;
    await ref
        .read(dayPlanRepositoryProvider)
        .setAvailableOverride(ref.read(todayProvider), minutes);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final bit = deviceVisibleBit(context);
    final budget = ref.watch(dayBudgetProvider(bit));
    final r = budget.result;
    String d(int minutes) => formatMinutes(Minutes(minutes));

    // [done] marks a finished item with the icon: not every embedded font
    // has a check mark glyph.
    Widget row(
      String label,
      String value, {
      bool bad = false,
      bool done = false,
    }) => Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.space.xxs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: tokens.typography.body)),
          if (done)
            Padding(
              padding: EdgeInsets.only(right: tokens.space.xs),
              child: AppIcon(
                AppIcons.check,
                size: 14,
                color: tokens.colors.textSecondary,
                semanticLabel: l10n.budgetItemDone,
              ),
            ),
          Text(
            value,
            style: tokens.typography.bodyStrong.copyWith(
              color: bad ? tokens.colors.danger : null,
            ),
          ),
        ],
      ),
    );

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
                      l10n.budgetTitle,
                      style: tokens.typography.heading,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  tokens.space.pageGutter,
                  0,
                  tokens.space.pageGutter,
                  tokens.space.xxl,
                ),
                children: [
                  AppCard(
                    child: Column(
                      children: [
                        row(l10n.budgetRoutinesName, d(r.routines)),
                        row(l10n.budgetJobs, d(r.jobs)),
                        row(l10n.budgetLeftName, d(r.remainingWork)),
                        if (r.remainingWork > 0)
                          row(
                            l10n.budgetFinishName,
                            timeOfDayText(
                              l10n,
                              r.finishMinute,
                              clock12: context.clock12,
                            ),
                            bad: r.mayNotFinish,
                          ),
                        row(l10n.budgetUsed, d(r.used)),
                      ],
                    ),
                  ),
                  if (l10n.budgetWarning(r) case final String warning)
                    Text(
                      warning,
                      style: tokens.typography.meta.copyWith(
                        color: tokens.colors.danger,
                      ),
                    ),
                  SizedBox(height: tokens.space.md),
                  Wrap(
                    spacing: tokens.space.xs,
                    children: [
                      AppButton(
                        label: budget.override == null
                            ? l10n.budgetOnlyToday
                            : l10n.budgetOverrideSet(d(budget.override!)),
                        small: true,
                        kind: ButtonKind.soft,
                        onPressed: () => unawaited(_pick(context, ref, l10n)),
                      ),
                      if (budget.override != null)
                        AppButton(
                          label: l10n.budgetOverrideClear,
                          small: true,
                          kind: ButtonKind.soft,
                          onPressed: () => unawaited(
                            ref
                                .read(dayPlanRepositoryProvider)
                                .setAvailableOverride(
                                  ref.read(todayProvider),
                                  null,
                                ),
                          ),
                        ),
                    ],
                  ),
                  SectionHeader(l10n.budgetItems),
                  if (budget.lines.isEmpty)
                    Text(l10n.budgetItemsEmpty, style: tokens.typography.meta),
                  if (budget.lines.isNotEmpty)
                    AppCard(
                      child: Column(
                        children: [
                          for (final line in budget.lines)
                            row(line.title, switch (line.item.remainingMin) {
                              null => l10n.budgetNoDuration,
                              0 when !line.item.isOpen => '',
                              final int left => d(left),
                            }, done: !line.item.isOpen),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

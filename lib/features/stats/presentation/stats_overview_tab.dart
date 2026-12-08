part of 'stats_tabs.dart';

/// "Genel": completed, focus, budget use and focus per day (ROADMAP 3.3.2).
class OverviewTab extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final o = ref.watch(statsOverviewProvider);
    final peak = o.focusByDay.fold<int>(
      0,
      (a, e) => e.minutes > a ? e.minutes : a,
    );
    final use = o.usage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: StatTile(
                label: l10n.statsCompleted,
                value: '${o.completed}',
              ),
            ),
            SizedBox(width: tokens.space.xs),
            Expanded(
              child: StatTile(label: l10n.statsFocus, value: _mins(o.focusMin)),
            ),
          ],
        ),
        SizedBox(height: tokens.space.xs),
        StatTile(
          label: l10n.statsBudgetUse,
          value: use == null
              ? l10n.statsNoPlanned
              : l10n.statsBudgetUseValue(
                  '${(use * 100).round()}',
                  _mins(o.usedMin),
                  _mins(o.plannedMin),
                ),
        ),
        SectionHeader(l10n.statsFocusByDay),
        if (o.focusByDay.isEmpty) _empty(context),
        for (final e in o.focusByDay.reversed.take(14))
          BarRow(
            label: todayDateText(l10n, e.date),
            value: _mins(e.minutes),
            fraction: peak == 0 ? 0 : e.minutes / peak,
          ),
      ],
    );
  }
}

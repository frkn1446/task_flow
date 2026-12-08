import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/theme/tokens/token_shape.dart';
import 'package:task_flow/core/widgets/kit/app_chip.dart';
import 'package:task_flow/core/widgets/kit/timer_card.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// `4:40` — hours and minutes without units (compact budget displays).
String formatClockDuration(int minutes) =>
    '${minutes ~/ 60}:${(minutes % 60).toString().padLeft(2, '0')}';

/// The day budget at a glance (FEATURES F, ROADMAP 2.1): how much is planned
/// as routines and tasks against the available time, and what is left.
/// Drawn as a segmented bar (Sade), property lines (Belge), a stat strip
/// (Gece), a bar with one line of text (Akış) or a ring card (Pastel).
class BudgetMeter extends StatelessWidget {
  const new({
    required this.routineMinutes,
    required this.taskMinutes,
    required this.availableMinutes,
    this.footer = const [],
    super.key,
  });

  final int routineMinutes;
  final int taskMinutes;
  final int availableMinutes;

  /// More lines of the same summary (time left, warnings); the card layout
  /// keeps them inside its card.
  final List<Widget> footer;

  int get _planned => routineMinutes + taskMinutes;

  int get _free => (availableMinutes - _planned).clamp(0, 1 << 30);

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    String d(int minutes) => formatMinutes(Minutes(minutes));
    final body = switch (tokens.structure.budgetLayout) {
      BudgetLayout.segmentedBar => _segmented(tokens, l10n, d),
      BudgetLayout.properties => _properties(tokens, l10n, d),
      BudgetLayout.strip => _strip(tokens, l10n),
      BudgetLayout.barLine => _barLine(tokens, l10n),
      BudgetLayout.ring => _ring(tokens, l10n, d),
    };
    if (footer.isEmpty || tokens.structure.budgetLayout == BudgetLayout.ring) {
      return body;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        body,
        SizedBox(height: tokens.space.xs),
        ...footer,
      ],
    );
  }

  Widget _segmented(
    ThemeTokens tokens,
    AppLocalizations l10n,
    String Function(int) d,
  ) {
    final type = tokens.typography;
    final colors = tokens.colors;
    int flex(int v) => v <= 0 ? 0 : v;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          runSpacing: tokens.space.xxs,
          children: [
            Text(l10n.budgetPlanned(d(_planned)), style: type.bodyStrong),
            Padding(
              padding: EdgeInsets.only(left: tokens.space.sm),
              child: Text(
                l10n.budgetAvailable(d(availableMinutes)),
                style: type.meta,
              ),
            ),
          ],
        ),
        SizedBox(height: tokens.space.xs + 2),
        SizedBox(
          height: 6,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (flex(routineMinutes) > 0)
                Expanded(
                  flex: flex(routineMinutes),
                  child: _segment('routines', colors.accentGraphic),
                ),
              if (routineMinutes > 0 && taskMinutes > 0)
                const SizedBox(width: 3),
              if (flex(taskMinutes) > 0)
                Expanded(
                  flex: flex(taskMinutes),
                  child: _segment(
                    'tasks',
                    colors.accentGraphic.withValues(alpha: 0.45),
                  ),
                ),
              if (_planned > 0 && _free > 0) const SizedBox(width: 3),
              if (_free > 0)
                Expanded(
                  flex: _free,
                  child: _segment('free', colors.budgetFree),
                ),
            ],
          ),
        ),
        SizedBox(height: tokens.space.xs + 2),
        Wrap(
          spacing: tokens.space.sm + 2,
          children: [
            Text(l10n.budgetRoutines(d(routineMinutes)), style: type.caption),
            Text(l10n.budgetTasks(d(taskMinutes)), style: type.caption),
            Text(l10n.budgetFree(d(_free)), style: type.caption),
          ],
        ),
      ],
    );
  }

  Widget _segment(String part, Color color) => DecoratedBox(
    key: ValueKey('budget-bar-$part'),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(3),
    ),
  );

  Widget _properties(
    ThemeTokens tokens,
    AppLocalizations l10n,
    String Function(int) d,
  ) {
    final type = tokens.typography;
    Widget line(String label, Widget value) => Padding(
      padding: EdgeInsets.only(bottom: tokens.space.xs),
      child: Row(
        children: [
          SizedBox(width: 110, child: Text(label, style: type.meta)),
          value,
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        line(
          l10n.budgetPlannedLabel,
          Text(
            '${d(_planned)} / ${d(availableMinutes)}',
            style: type.meta.copyWith(color: tokens.colors.text),
          ),
        ),
        line(l10n.budgetFreeLabel, AppChip(d(_free), tonalIndex: 0)),
      ],
    );
  }

  Widget _strip(ThemeTokens tokens, AppLocalizations l10n) {
    final type = tokens.typography;
    final colors = tokens.colors;
    Widget cell(String label, String value, {bool last = false, Color? color}) {
      return Expanded(
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.space.sm,
            vertical: tokens.space.xs + 2,
          ),
          decoration: BoxDecoration(
            border: last
                ? null
                : Border(right: BorderSide(color: colors.divider)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: type.caption.copyWith(fontSize: 11)),
              Text(
                value,
                style: type.bodyStrong.copyWith(
                  fontSize: 16,
                  color: color,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        border: Border.all(color: colors.divider),
        borderRadius: BorderRadius.circular(tokens.radii.card - 2),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            cell(l10n.budgetPlannedLabel, formatClockDuration(_planned)),
            cell(
              l10n.budgetAvailableLabel,
              formatClockDuration(availableMinutes),
            ),
            cell(
              l10n.budgetFreeLabel,
              formatClockDuration(_free),
              last: true,
              color: colors.accentText,
            ),
          ],
        ),
      ),
    );
  }

  Widget _barLine(ThemeTokens tokens, AppLocalizations l10n) {
    final type = tokens.typography;
    final fraction = availableMinutes <= 0
        ? 0.0
        : (_planned / availableMinutes).clamp(0, 1).toDouble();
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              height: 6,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ColoredBox(color: tokens.colors.budgetFree),
                  ),
                  FractionallySizedBox(
                    widthFactor: fraction,
                    heightFactor: 1,
                    child: ColoredBox(
                      key: const ValueKey('budget-bar-planned'),
                      color: tokens.colors.accentGraphic,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: tokens.space.sm - 2),
        Text(
          l10n.budgetBarLine(
            formatClockDuration(_planned),
            formatClockDuration(availableMinutes),
            formatClockDuration(_free),
          ),
          style: type.caption,
        ),
      ],
    );
  }

  Widget _ring(
    ThemeTokens tokens,
    AppLocalizations l10n,
    String Function(int) d,
  ) {
    final type = tokens.typography;
    final fraction = availableMinutes <= 0
        ? 0.0
        : (_planned / availableMinutes).clamp(0, 1).toDouble();
    return Container(
      padding: EdgeInsets.all(tokens.space.md),
      decoration: BoxDecoration(
        color: tokens.colors.surface,
        borderRadius: BorderRadius.circular(tokens.radii.card + 2),
        boxShadow: tokens.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TimerRing(progress: fraction, size: 64, strokeWidth: 8),
              SizedBox(width: tokens.space.md - 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.budgetPlannedShort(d(_planned)),
                      style: type.heading,
                    ),
                    SizedBox(height: tokens.space.xxs / 2),
                    Text(
                      l10n.budgetAvailableFree(d(availableMinutes), d(_free)),
                      style: type.meta,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (footer.isNotEmpty) ...[
            SizedBox(height: tokens.space.sm),
            ...footer,
          ],
        ],
      ),
    );
  }
}

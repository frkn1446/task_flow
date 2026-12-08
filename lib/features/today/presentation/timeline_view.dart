import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/format/format.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/today/domain/timeline_entry.dart';
import 'package:task_flow/features/today/presentation/timeline_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// A time of day, past midnight included, in the chosen clock.
String _clock(BuildContext context, int minutes) => timeOfDayText(
  AppLocalizations.of(context),
  minutes % (24 * 60),
  clock12: context.clock12,
);

/// The Bugün timeline (DESIGN §3.1, ROADMAP 2.5.2): blocks in time order,
/// fixed-time routines outlined, the "now" line and the end time of the day.
class TimelineView extends ConsumerWidget {
  const new({required this.deviceBit, this.leading = const [], super.key});

  final int deviceBit;

  /// Slivers that scroll with the timeline, above it (the page's title).
  final List<Widget> leading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final data = ref.watch(todayTimelineProvider(deviceBit));
    final entries = data.entries;
    var nowAt = entries.indexWhere((e) => e.startMin > data.nowMin);
    if (nowAt < 0) nowAt = entries.length;
    final end = data.endMin;
    final blocks = [
      for (var i = 0; i <= entries.length; i++) ...[
        if (i == nowAt)
          _NowLine(label: l10n.timelineNow(_clock(context, data.nowMin))),
        if (i < entries.length) _Block(entry: entries[i]),
      ],
      SizedBox(height: tokens.space.md),
      Text(
        end == null
            ? l10n.timelineEmpty
            : end > 24 * 60
            ? l10n.timelineEndNextDay(_clock(context, end))
            : l10n.timelineEnd(_clock(context, end)),
        key: const ValueKey('timeline-end'),
        style: tokens.typography.bodyStrong,
      ),
    ];
    return CustomScrollView(
      key: const ValueKey('today-timeline'),
      slivers: [
        ...leading,
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            tokens.space.pageGutter,
            tokens.space.xs,
            tokens.space.pageGutter,
            fabClearance(tokens),
          ),
          sliver: SliverList.list(children: blocks),
        ),
      ],
    );
  }
}

class _NowLine extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      key: const ValueKey('timeline-now'),
      padding: EdgeInsets.symmetric(vertical: tokens.space.xs),
      child: Row(
        children: [
          Text(
            label,
            style: tokens.typography.caption.copyWith(
              color: tokens.colors.accentText,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(width: tokens.space.xs),
          Expanded(child: Container(height: 2, color: tokens.colors.accent)),
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const new({required this.entry});

  final TimelineEntry entry;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final l10n = AppLocalizations.of(context);
    final palette = tokens.projectPalette;
    final tint = palette[(entry.colorIndex ?? 0) % palette.length];
    final height = (entry.durationMin * 1.1).clamp(48, 140).toDouble();
    final faint = entry.past;
    final range = l10n.timelineRange(
      _clock(context, entry.startMin),
      _clock(context, entry.endMin),
    );
    final span = formatMinutes(Minutes(entry.durationMin));
    return Tappable(
      onTap: entry.taskId == null
          ? null
          : () => context.push('/task/${entry.taskId}'),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: tokens.space.xxs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              // "ÖS 7:40" is wider than "19:40".
              width: context.clock12 ? 64 : 52,
              child: Text(
                _clock(context, entry.startMin),
                style: tokens.typography.caption.copyWith(
                  fontWeight: entry.fixed ? FontWeight.w800 : FontWeight.w600,
                  color: faint ? colors.textFaint : colors.textSecondary,
                ),
              ),
            ),
            Expanded(
              child: Container(
                key: ValueKey('timeline-${entry.id}'),
                constraints: BoxConstraints(minHeight: height),
                decoration: BoxDecoration(
                  color: entry.fixed ? null : tint.withValues(alpha: 0.18),
                  border: entry.fixed
                      ? Border.all(color: colors.divider)
                      : null,
                  borderRadius: BorderRadius.circular(tokens.radii.block),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(tokens.radii.block),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          width: 4,
                          color: faint ? colors.textGhost : tint,
                        ),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.all(tokens.space.xs),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: tokens.typography.bodyStrong.copyWith(
                                    color: faint
                                        ? colors.textFaint
                                        : colors.text,
                                  ),
                                ),
                                Text(
                                  '$range · $span',
                                  style: tokens.typography.caption,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

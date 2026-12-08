part of 'task_row.dart';

/// Akış: time column, duration capsule, and the task text.
class _TimelineRow extends StatelessWidget {
  const new({required this.row});

  final TaskRow row;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final tone = colors.tonals[row.tonalIndex % colors.tonals.length];
    final state = row.state;
    final done = state == TaskRowState.done || state == TaskRowState.skipped;
    final running = state == TaskRowState.running;
    final queued = state == TaskRowState.queued;
    final minutes = row.capsuleMinutes ?? 20;
    final capsuleHeight = (30 + minutes * 0.9).clamp(30, 96).toDouble();
    final timeStyle = tokens.typography.caption.copyWith(
      color: running
          ? colors.accentText
          : (done ? colors.textFaint : colors.textSecondary),
      fontWeight: running ? FontWeight.w800 : FontWeight.w600,
    );
    final capsule = Container(
      width: 30,
      height: capsuleHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: done
            ? tone.background.withValues(alpha: 0.6)
            : (queued
                  ? tone.background.withValues(alpha: 0.35)
                  : tone.background),
        borderRadius: BorderRadius.circular(15),
      ),
      child: done ? AppIcon(AppIcons.check, size: 14, color: tone.text) : null,
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (row.rangeLabel != null)
          Text(
            row.rangeLabel!,
            style: tokens.typography.caption.copyWith(
              color: done ? colors.textFaint : colors.textSecondary,
            ),
          ),
        Text(
          row.title,
          style: _titleStyle(tokens, state, strong: true),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (row.duration != null)
          Text(row.duration!, style: tokens.typography.caption),
        if (row.subtitle != null)
          Text(row.subtitle!, style: tokens.typography.meta),
      ],
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: row.onTap,
      child: Padding(
        padding: EdgeInsets.only(bottom: tokens.space.sm + 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 40,
              child: Padding(
                padding: EdgeInsets.only(top: capsuleHeight / 2 - 8),
                child: Text(row.timeLabel ?? '', style: timeStyle),
              ),
            ),
            SizedBox(width: tokens.space.xs),
            Tappable(
              onTap: row.onToggle,
              semanticLabel: row.title,
              selected: state == TaskRowState.done,
              child: capsule,
            ),
            SizedBox(width: tokens.space.sm),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: capsuleHeight > 48 ? 8 : 4),
                child: text,
              ),
            ),
            if (row.badge != null)
              Padding(
                padding: EdgeInsets.only(left: tokens.space.xs, top: 6),
                child: row.badge,
              ),
            if (row.onStart != null &&
                (state == TaskRowState.open || state == TaskRowState.running))
              AppIconButton(
                icon: running ? AppIcons.pause : AppIcons.play,
                onPressed: row.onStart,
                semanticLabel: running
                    ? AppLocalizations.of(context).actionPause
                    : AppLocalizations.of(context).actionStart,
                size: 36,
              ),
          ],
        ),
      ),
    );
  }
}

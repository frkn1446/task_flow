import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/theme/tokens/token_shape.dart';
import 'package:task_flow/core/widgets/icons/app_icon.dart';
import 'package:task_flow/core/widgets/icons/app_icons.dart';
import 'package:task_flow/core/widgets/kit/app_button.dart';
import 'package:task_flow/core/widgets/kit/app_check.dart';
import 'package:task_flow/core/widgets/kit/app_chip.dart';
import 'package:task_flow/core/widgets/kit/tappable.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// State of a task row (DECISIONS D3, 1.2.7).
enum TaskRowState {
  /// Not done yet.
  open,

  /// Done: struck through and quiet.
  done,

  /// The timer runs on it.
  running,

  /// A later step of a sequential project: faded, no check.
  queued,

  /// "Beklemede".
  waiting,

  /// "Atla".
  skipped,
}

/// Priority; the bars (Gece), chip (Belge) or text (others) follow the
/// theme.
enum TaskPriority { none, low, medium, high }

/// One task in a list. The layout follows the theme (DESIGN §6): hairline
/// rows (Sade, Gece), plain indented rows with tag chips (Belge), white
/// cards (Pastel) or timeline entries with a duration capsule (Akış).
class TaskRow extends StatelessWidget {
  const new({
    required this.title,
    this.state = TaskRowState.open,
    this.duration,
    this.priority = TaskPriority.none,
    this.taskId,
    this.timeLabel,
    this.rangeLabel,
    this.capsuleMinutes,
    this.tonalIndex = 0,
    this.subtitle,
    this.badge,
    this.onToggle,
    this.onStart,
    this.onTap,
    super.key,
  });

  final String title;
  final TaskRowState state;

  /// `25 dk`.
  final String? duration;
  final TaskPriority priority;

  /// Gece: `TEZ-12`.
  final String? taskId;

  /// Akış: start time in the time column (`10:15`).
  final String? timeLabel;

  /// Akış: `07:30 – 07:50` above the title.
  final String? rangeLabel;

  /// Akış: length of the capsule.
  final int? capsuleMinutes;

  /// Akış: capsule colour family.
  final int tonalIndex;

  /// A quiet extra line under the title, inside the row (or card).
  final String? subtitle;

  /// A small widget (e.g. a streak chip) at the end of the row, inside it.
  final Widget? badge;

  /// Tick or untick.
  final VoidCallback? onToggle;

  /// Start the timer (shows the play button).
  final VoidCallback? onStart;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    if (tokens.structure.rowLayout == RowLayout.capsule) {
      return _TimelineRow(row: this);
    }
    return _StandardRow(row: this);
  }
}

String priorityLabel(AppLocalizations l10n, TaskPriority priority) =>
    switch (priority) {
      TaskPriority.high => l10n.priorityHigh,
      TaskPriority.medium => l10n.priorityMedium,
      TaskPriority.low => l10n.priorityLow,
      TaskPriority.none => '',
    };

CheckState _checkState(TaskRowState state) => switch (state) {
  TaskRowState.done => CheckState.done,
  TaskRowState.skipped => CheckState.skipped,
  _ => CheckState.empty,
};

TextStyle _titleStyle(
  ThemeTokens tokens,
  TaskRowState state, {
  bool strong = false,
}) {
  final base = strong ? tokens.typography.bodyStrong : tokens.typography.body;
  return switch (state) {
    TaskRowState.done || TaskRowState.skipped => base.copyWith(
      color: tokens.colors.textFaint,
      decoration: TextDecoration.lineThrough,
      decorationColor: tokens.colors.textFaint,
    ),
    TaskRowState.queued => base.copyWith(
      color: tokens.colors.textGhost,
      fontSize: base.fontSize! - 1,
    ),
    TaskRowState.running => tokens.typography.bodyStrong.copyWith(
      color: tokens.colors.accentText,
    ),
    TaskRowState.waiting => base.copyWith(color: tokens.colors.textSecondary),
    TaskRowState.open => base,
  };
}

class _StandardRow extends StatelessWidget {
  const new({required this.row});

  final TaskRow row;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final layout = tokens.structure.rowLayout;
    final colors = tokens.colors;
    final state = row.state;
    final twoLine = layout == RowLayout.hairline;
    final indent = tokens.structure.rowIndent;

    // Queued steps are plain faded text, indented under the check column.
    if (state == TaskRowState.queued) {
      return Padding(
        padding: EdgeInsets.only(
          left: indent + tokens.structure.checkSize + tokens.space.sm,
          top: tokens.space.xxs,
          bottom: tokens.space.xxs,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(row.title, style: _titleStyle(tokens, state)),
            if (row.subtitle != null)
              Text(row.subtitle!, style: tokens.typography.meta),
          ],
        ),
      );
    }

    final priorityText = priorityLabel(l10n, row.priority);
    final metaParts = [
      if (row.duration != null) row.duration!,
      if (twoLine || layout == RowLayout.card)
        if (row.priority != TaskPriority.none) priorityText,
      if (state == TaskRowState.waiting) l10n.taskStatusWaiting,
      if (state == TaskRowState.skipped) l10n.taskStatusSkipped,
    ];

    final titleWidget = Text(
      row.title,
      style: _titleStyle(tokens, state),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
    final prefix = <Widget>[
      if (tokens.structure.showPriorityBars &&
          row.priority != TaskPriority.none)
        Padding(
          padding: EdgeInsets.only(right: tokens.space.xs),
          child: _PriorityBars(priority: row.priority),
        ),
      if (tokens.structure.showTaskIds && row.taskId != null)
        Padding(
          padding: EdgeInsets.only(right: tokens.space.xs),
          child: Text(row.taskId!, style: tokens.typography.mono),
        ),
    ];

    final Widget middle;
    if (twoLine || row.subtitle != null) {
      middle = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          titleWidget,
          if (twoLine && metaParts.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                metaParts.join(' · '),
                style: tokens.typography.caption,
              ),
            ),
          if (row.subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(row.subtitle!, style: tokens.typography.meta),
            ),
        ],
      );
    } else {
      middle = titleWidget;
    }

    final trailing = <Widget>[
      if (!twoLine && metaParts.isNotEmpty)
        Padding(
          padding: EdgeInsets.only(left: tokens.space.xs),
          child: Text(metaParts.join(' · '), style: tokens.typography.caption),
        ),
      if (layout == RowLayout.plain && row.priority != TaskPriority.none)
        Padding(
          padding: EdgeInsets.only(left: tokens.space.xs),
          child: AppChip(priorityText, tonalIndex: 3),
        ),
      if (row.badge != null)
        Padding(
          padding: EdgeInsets.only(left: tokens.space.xs),
          child: row.badge,
        ),
      if (row.onStart != null &&
          (state == TaskRowState.open || state == TaskRowState.running))
        AppIconButton(
          icon: state == TaskRowState.running ? AppIcons.pause : AppIcons.play,
          filledIcon: true,
          onPressed: row.onStart,
          semanticLabel: state == TaskRowState.running
              ? l10n.actionPause
              : l10n.actionStart,
          size: 32,
          style: IconButtonStyle.outline,
        ),
    ];

    final content = Row(
      children: [
        Tappable(
          onTap: row.onToggle,
          semanticLabel: row.title,
          selected: state == TaskRowState.done,
          child: AppCheck(_checkState(state)),
        ),
        SizedBox(width: tokens.space.xxs),
        ...prefix,
        Expanded(child: middle),
        ...trailing,
      ],
    );

    // The 44 dp check target already gives rows their height.
    final padded = Padding(
      padding: EdgeInsets.symmetric(
        vertical: layout == RowLayout.card ? tokens.space.xxs / 2 : 0,
        horizontal: layout == RowLayout.card ? tokens.space.sm : 0,
      ),
      child: content,
    );

    final decorated = switch (layout) {
      RowLayout.card => Container(
        margin: EdgeInsets.only(bottom: tokens.space.xs),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(tokens.radii.card - 4),
          boxShadow: tokens.cardShadow,
        ),
        child: padded,
      ),
      RowLayout.hairline => DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.dividerRow)),
        ),
        child: padded,
      ),
      RowLayout.hairlineTop => DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.dividerRow)),
        ),
        child: padded,
      ),
      _ => Padding(
        padding: EdgeInsets.only(left: indent),
        child: padded,
      ),
    };

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: row.onTap,
      child: decorated,
    );
  }
}

/// Three small bars, filled up to the priority (Gece).
class _PriorityBars extends StatelessWidget {
  const new({required this.priority});

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final level = switch (priority) {
      TaskPriority.low => 1,
      TaskPriority.medium => 2,
      TaskPriority.high => 3,
      TaskPriority.none => 0,
    };
    return Semantics(
      label: priorityLabel(AppLocalizations.of(context), priority),
      child: ExcludeSemantics(
        child: SizedBox(
          width: 14,
          height: 14,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 1; i <= 3; i++) ...[
                Container(
                  width: 3,
                  height: 3.0 + i * 3,
                  decoration: BoxDecoration(
                    color: i <= level
                        ? tokens.colors.text
                        : tokens.colors.checkboxBorder,
                    borderRadius: BorderRadius.circular(0.6),
                  ),
                ),
                if (i < 3) const SizedBox(width: 1.5),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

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

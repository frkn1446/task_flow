import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/format/duration_format.dart';
import 'package:task_flow/core/format/minutes.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/tasks/domain/task.dart';
import 'package:task_flow/features/tasks/presentation/task_labels.dart';
import 'package:task_flow/features/tasks/presentation/task_list_settings.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Length of the "done" preview before a task leaves the list: the check,
/// then the strike-through and blur (DECISIONS D3, 300 ms).
const completionPreview = Duration(milliseconds: 300);

/// How long the new active task keeps its accent tint.
const highlightDuration = Duration(milliseconds: 1200);

/// One task in a project list: the themed row plus swipe actions, a long
/// press, the "just done" preview and the "now it is your turn" tint.
class TaskTile extends StatelessWidget {
  const new({
    required this.task,
    required this.state,
    required this.swipeRight,
    required this.swipeLeft,
    required this.onToggle,
    required this.onTap,
    required this.onLongPress,
    required this.onSwipe,
    this.onStart,
    this.overdueText,
    this.subtitle,
    this.badge,
    this.completing = false,
    this.highlight = false,
    super.key,
  });

  final Task task;
  final TaskRowState state;
  final SwipeAction swipeRight;
  final SwipeAction swipeLeft;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  /// Called with the action of the swiped direction; the row stays put, the
  /// list moves it when the data changes.
  final ValueChanged<SwipeAction> onSwipe;
  final VoidCallback? onStart;

  /// "3 gün gecikti": shown in front of the duration when the deadline has
  /// passed.
  final String? overdueText;

  /// A quiet line under the title.
  final String? subtitle;
  final Widget? badge;

  /// The check was just pressed: show the task as done for a moment.
  final bool completing;

  /// The task has just become the active one.
  final bool highlight;

  String? _duration(int? minutes) {
    final parts = [
      ?overdueText,
      if (minutes != null) formatMinutes(Minutes(minutes)),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final minutes = task.estimateMin;
    Widget row = TaskRow(
      title: task.title,
      state: completing ? TaskRowState.done : state,
      duration: _duration(minutes),
      subtitle: subtitle,
      badge: badge,
      priority: rowPriority(task.priority),
      onToggle: onToggle,
      onTap: onTap,
      onStart: onStart,
    );

    if (completing) row = _CompletingPreview(child: row);
    if (highlight) row = _Highlight(child: row);

    final canSwipe = state == TaskRowState.open && !completing;
    final direction = switch ((
      canSwipe && swipeRight != SwipeAction.none,
      canSwipe && swipeLeft != SwipeAction.none,
    )) {
      (true, true) => DismissDirection.horizontal,
      (true, false) => DismissDirection.startToEnd,
      (false, true) => DismissDirection.endToStart,
      _ => DismissDirection.none,
    };

    final pressable = GestureDetector(
      behavior: HitTestBehavior.translucent,
      onLongPress: onLongPress,
      child: row,
    );
    if (direction == DismissDirection.none) return pressable;

    return Dismissible(
      key: ValueKey('swipe:${task.id}'),
      direction: direction,
      background: _SwipeBackground(
        action: swipeRight,
        alignment: Alignment.centerLeft,
        color: tokens.colors.accent,
      ),
      secondaryBackground: _SwipeBackground(
        action: swipeLeft,
        alignment: Alignment.centerRight,
        color: tokens.colors.textSecondary,
      ),
      confirmDismiss: (direction) async {
        onSwipe(
          direction == DismissDirection.startToEnd ? swipeRight : swipeLeft,
        );
        return false;
      },
      child: pressable,
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const new({
    required this.action,
    required this.alignment,
    required this.color,
  });

  final SwipeAction action;
  final Alignment alignment;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final label = switch (action) {
      SwipeAction.complete => l10n.actionComplete,
      SwipeAction.postpone => l10n.actionPostpone,
      SwipeAction.none => '',
    };
    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: tokens.space.md),
      color: color.withValues(alpha: 0.14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (action == SwipeAction.complete)
            AppIcon(AppIcons.check, size: 18, color: color),
          if (action == SwipeAction.complete) SizedBox(width: tokens.space.xs),
          Text(
            label,
            style: tokens.typography.bodyStrong.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

/// Blurs and quiets its child over [completionPreview].
class _CompletingPreview extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: completionPreview,
    builder: (context, t, child) => Opacity(
      opacity: 1 - 0.4 * t,
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 2.5 * t, sigmaY: 2.5 * t),
        child: child,
      ),
    ),
    child: child,
  );
}

/// An accent tint that fades away over [highlightDuration].
class _Highlight extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tint = context.tokens.colors.accent;
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(
        begin: tint.withValues(alpha: 0.16),
        end: tint.withValues(alpha: 0),
      ),
      duration: highlightDuration,
      builder: (context, color, child) =>
          ColoredBox(color: color ?? tint.withValues(alpha: 0), child: child),
      child: child,
    );
  }
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/theme/tokens/token_shape.dart';
import 'package:task_flow/core/widgets/icons/app_icons.dart';
import 'package:task_flow/core/widgets/kit/app_button.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// A progress ring: a track and an arc from the top, clockwise (the timer
/// ring of Gece, the day ring of Pastel).
class TimerRing extends StatelessWidget {
  const new({
    required this.progress,
    this.size = 34,
    this.strokeWidth = 3,
    this.color,
    super.key,
  });

  /// 0–1.
  final double progress;
  final double size;
  final double strokeWidth;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(
            progress: progress.clamp(0, 1).toDouble(),
            color: color ?? tokens.colors.accentGraphic,
            track: tokens.colors.budgetFree,
            strokeWidth: strokeWidth,
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const new({
    required this.progress,
    required this.color,
    required this.track,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final Color track;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawArc(rect, 0, math.pi * 2, false, paint..color = track)
      ..drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        paint..color = color,
      );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.track != track ||
      old.strokeWidth != strokeWidth;
}

/// The running timer on the Today screen. The layout follows the theme: a
/// dark card (Sade), a note box (Belge), a bordered card with a ring and a
/// task id (Gece), a white card (Akış) or a tinted card (Pastel).
class TimerCard extends StatelessWidget {
  const new({
    required this.title,
    required this.caption,
    required this.remaining,
    required this.running,
    required this.onToggle,
    this.taskId,
    this.progress = 0.75,
    this.overtime = false,
    super.key,
  });

  final String title;

  /// `Çalışıyor · Tez`, on one line: what matters stands first.
  final String caption;

  /// `18:42`.
  final String remaining;

  /// Shows pause when running, play otherwise.
  final bool running;
  final VoidCallback onToggle;

  /// Gece: `TEZ-12`.
  final String? taskId;

  /// 0–1, drawn by the ring (Gece).
  final double progress;

  /// The plan is used up: said in words and in the warning colour.
  final bool overtime;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final alert = overtime ? colors.timerAlert : null;
    final type = tokens.typography;
    final l10n = AppLocalizations.of(context);
    final toggleLabel = running ? l10n.actionPause : l10n.actionResume;
    final remainingText = overtime
        ? l10n.timerOvertimeOf(remaining)
        : l10n.timerRemaining(remaining);

    /// The big number, with what it means under it once it is overtime.
    Widget digits(Color color) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          remaining,
          style: type.timerDigits.copyWith(color: alert ?? color),
        ),
        if (overtime)
          Text(
            l10n.timerNotifOvertime,
            style: type.caption.copyWith(color: alert),
          ),
      ],
    );

    Widget iconButton(double size) => AppIconButton(
      icon: running ? AppIcons.pause : AppIcons.play,
      filledIcon: true,
      onPressed: onToggle,
      semanticLabel: toggleLabel,
      size: size,
    );

    switch (tokens.structure.timerLayout) {
      case TimerLayout.darkCard:
        return _shell(
          tokens,
          color: colors.timerCard,
          radius: tokens.radii.card,
          padding: tokens.space.md,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.caption.copyWith(color: colors.timerCaption),
                    ),
                    SizedBox(height: tokens.space.xxs),
                    Text(
                      title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: type.bodyStrong.copyWith(
                        color: colors.onTimerCard,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: tokens.space.xs),
              digits(colors.onTimerCard),
              SizedBox(width: tokens.space.sm + 2),
              iconButton(40),
            ],
          ),
        );
      case TimerLayout.note:
        return _shell(
          tokens,
          color: colors.timerCard,
          radius: tokens.radii.card,
          padding: tokens.space.sm,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: type.bodyStrong,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '$remainingText · $caption',
                      style: type.meta.copyWith(color: alert),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              AppButton(label: toggleLabel, onPressed: onToggle, small: true),
            ],
          ),
        );
      case TimerLayout.bordered:
        return _shell(
          tokens,
          color: colors.timerCard,
          radius: tokens.radii.card,
          padding: tokens.space.sm,
          border: colors.timerBorder,
          child: Row(
            children: [
              TimerRing(progress: progress, color: alert),
              SizedBox(width: tokens.space.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: type.bodyStrong,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      children: [
                        if (taskId != null) ...[
                          Text(taskId!, style: type.mono),
                          Text(' · ', style: type.caption),
                        ],
                        Flexible(
                          child: Text(
                            remainingText,
                            style: type.caption.copyWith(color: alert),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              iconButton(32),
            ],
          ),
        );
      case TimerLayout.card:
        return _shell(
          tokens,
          color: colors.timerCard,
          radius: tokens.radii.card,
          padding: tokens.space.sm,
          shadow: tokens.cardShadow,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.caption.copyWith(
                        color: colors.timerCaption,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      title,
                      style: type.bodyStrong,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      remainingText,
                      style: type.caption.copyWith(color: alert),
                    ),
                  ],
                ),
              ),
              iconButton(36),
            ],
          ),
        );
      case TimerLayout.tonal:
        return _shell(
          tokens,
          color: colors.timerCard,
          radius: tokens.radii.card,
          padding: tokens.space.md - 2,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.caption.copyWith(
                        color: colors.timerCaption,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: tokens.space.xxs / 2),
                    Text(
                      title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: type.bodyStrong.copyWith(
                        color: colors.onTimerCard,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: tokens.space.xs),
              digits(colors.timerCaption),
              SizedBox(width: tokens.space.sm),
              iconButton(40),
            ],
          ),
        );
    }
  }

  Widget _shell(
    ThemeTokens tokens, {
    required Color color,
    required double radius,
    required double padding,
    required Widget child,
    Color? border,
    List<BoxShadow> shadow = const [],
  }) {
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: border == null
            ? null
            : Border.all(color: border, width: tokens.borders.hairline),
        boxShadow: shadow,
      ),
      child: child,
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/theme/tokens/token_shape.dart';

/// What a check mark shows.
enum CheckState {
  /// Empty box.
  empty,

  /// Filled with the accent and a tick.
  done,

  /// Dashed box: a check item that waits for "Yaptım" / "Gerek yok".
  dashed,

  /// Muted box with a cross: skipped.
  skipped,
}

/// The check mark of task and check rows: a circle or a square depending on
/// the theme (`structure.checkShape`), 16–30 dp. Purely visual; wrap it in a
/// `Tappable` to make it interactive.
class AppCheck extends StatelessWidget {
  const new(this.state, {this.size, super.key});

  final CheckState state;

  /// Defaults to the theme's check size.
  final double? size;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final side = size ?? tokens.structure.checkSize;
    return SizedBox(
      width: side,
      height: side,
      child: CustomPaint(
        painter: _CheckPainter(
          state: state,
          round: tokens.structure.checkShape == CheckShape.circle,
          radius: tokens.structure.checkRadius,
          border: tokens.colors.checkboxBorder,
          fill: tokens.colors.accentGraphic,
          mark: tokens.colors.onAccent,
          muted: tokens.colors.textFaint,
          stroke: tokens.borders.control,
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  const new({
    required this.state,
    required this.round,
    required this.radius,
    required this.border,
    required this.fill,
    required this.mark,
    required this.muted,
    required this.stroke,
  });

  final CheckState state;
  final bool round;
  final double radius;
  final Color border;
  final Color fill;
  final Color mark;
  final Color muted;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.width;
    final r = round ? side / 2 : radius.clamp(0, side / 2).toDouble();
    final inset = stroke / 2;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(inset, inset, side - stroke, side - stroke),
      Radius.circular(r),
    );
    switch (state) {
      case CheckState.empty:
        canvas.drawRRect(rect, _line(border));
      case CheckState.done:
        canvas
          ..drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(0, 0, side, side),
              Radius.circular(r),
            ),
            Paint()..color = fill,
          )
          ..drawPath(
            Path()
              ..moveTo(side * 0.27, side * 0.52)
              ..lineTo(side * 0.43, side * 0.67)
              ..lineTo(side * 0.74, side * 0.34),
            _line(mark, width: (side * 0.1).clamp(1.8, 3.2)),
          );
      case CheckState.dashed:
        final path = Path()..addRRect(rect);
        final dashed = Path();
        for (final metric in path.computeMetrics()) {
          var distance = 0.0;
          while (distance < metric.length) {
            dashed.addPath(
              metric.extractPath(distance, distance + 3.2),
              Offset.zero,
            );
            distance += 6;
          }
        }
        canvas.drawPath(dashed, _line(border));
      case CheckState.skipped:
        canvas
          ..drawRRect(rect, _line(muted))
          ..drawLine(
            Offset(side * 0.3, side * 0.3),
            Offset(side * 0.7, side * 0.7),
            _line(muted),
          )
          ..drawLine(
            Offset(side * 0.7, side * 0.3),
            Offset(side * 0.3, side * 0.7),
            _line(muted),
          );
    }
  }

  Paint _line(Color color, {double? width}) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width ?? stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = color;

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.state != state ||
      old.round != round ||
      old.border != border ||
      old.fill != fill ||
      old.mark != mark ||
      old.stroke != stroke;
}

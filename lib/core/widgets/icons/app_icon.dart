import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/icons/app_icons.dart';
import 'package:task_flow/core/widgets/icons/svg_path.dart';

final _pathCache = <String, Path>{};

Path _path(String data) =>
    _pathCache.putIfAbsent(data, () => parseSvgPath(data));

/// Draws an [AppIconData] at [size] in [color] with the theme's stroke width
/// (or [stroke], in 24-grid units). Decorative unless [semanticLabel] is set.
class AppIcon extends StatelessWidget {
  const new(
    this.icon, {
    this.size = 20,
    this.color,
    this.stroke,
    this.semanticLabel,
    super.key,
  });

  final AppIconData icon;
  final double size;
  final Color? color;
  final double? stroke;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final painted = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _IconPainter(
          icon,
          color ?? tokens.colors.text,
          stroke ?? tokens.iconStroke,
        ),
      ),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: painted);
    return Semantics(label: semanticLabel, image: true, child: painted);
  }
}

class _IconPainter extends CustomPainter {
  const new(this.icon, this.color, this.stroke);

  final AppIconData icon;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    final fill = Paint()..color = color;
    for (final shape in icon.shapes) {
      final paint = shape.filled ? fill : line;
      switch (shape) {
        case PathShape(:final data):
          canvas.drawPath(_path(data), paint);
        case CircleShape(:final cx, :final cy, :final r):
          canvas.drawCircle(Offset(cx, cy), r, paint);
        case RectShape(
          :final x,
          :final y,
          :final width,
          :final height,
          :final radius,
        ):
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, width, height),
              Radius.circular(radius),
            ),
            paint,
          );
      }
    }
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.icon != icon || old.color != color || old.stroke != stroke;
}

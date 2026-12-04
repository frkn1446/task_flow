import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';

/// A labelled horizontal bar: [fraction] of the width (0–1) and a value text.
class BarRow extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.fraction,
    super.key,
  });

  final String label;
  final String value;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.space.xxs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.body,
                ),
              ),
              Text(value, style: tokens.typography.caption),
            ],
          ),
          SizedBox(height: tokens.space.xxs),
          Container(
            height: 6,
            decoration: BoxDecoration(
              color: tokens.colors.divider,
              borderRadius: BorderRadius.circular(3),
            ),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: fraction.clamp(0, 1).toDouble(),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: tokens.colors.accent,
                  borderRadius: BorderRadius.circular(3),
                ),
                child: const SizedBox(height: 6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A big number with a caption.
class StatTile extends StatelessWidget {
  const new({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: EdgeInsets.all(tokens.space.sm),
      decoration: BoxDecoration(
        border: Border.all(color: tokens.colors.divider),
        borderRadius: BorderRadius.circular(tokens.radii.card - 4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: tokens.typography.caption),
          Text(value, style: tokens.typography.heading),
        ],
      ),
    );
  }
}

/// A small line chart of one or two series with the same number of points.
/// The first series is drawn thin and faint (the plan), the second strong.
class LineChart extends StatelessWidget {
  const new({required this.strong, this.faint = const [], super.key});

  final List<double> strong;
  final List<double> faint;

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;
    return SizedBox(
      height: 96,
      width: double.infinity,
      child: CustomPaint(
        painter: _LinePainter(
          strong: strong,
          faint: faint,
          strongColor: colors.accentStrong,
          faintColor: colors.textFaint,
          gridColor: colors.divider,
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  const new({
    required this.strong,
    required this.faint,
    required this.strongColor,
    required this.faintColor,
    required this.gridColor,
  });

  final List<double> strong;
  final List<double> faint;
  final Color strongColor;
  final Color faintColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      Paint()..color = gridColor,
    );
    var top = 0.0;
    for (final v in [...strong, ...faint]) {
      if (v > top) top = v;
    }
    if (top <= 0) return;
    void draw(List<double> values, Color color, double width) {
      if (values.isEmpty) return;
      final path = Path();
      for (var i = 0; i < values.length; i++) {
        final x = values.length == 1
            ? size.width / 2
            : size.width * i / (values.length - 1);
        final y = size.height - (size.height - 4) * values[i] / top;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width,
      );
      if (values.length == 1) {
        canvas.drawCircle(
          Offset(
            size.width / 2,
            size.height - (size.height - 4) * values[0] / top,
          ),
          3,
          Paint()..color = color,
        );
      }
    }

    draw(faint, faintColor, 1.5);
    draw(strong, strongColor, 2.5);
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.strong != strong || old.faint != faint;
}

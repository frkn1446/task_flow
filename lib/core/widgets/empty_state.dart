import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Quiet empty state: a thin line illustration, a title and an optional
/// message and action (DESIGN §6 rule 8: plain text, no cartoon art).
class EmptyState extends StatelessWidget {
  const new({this.title, this.message, this.action, super.key});

  /// Defaults to "Burada henüz bir şey yok".
  final String? title;
  final String? message;

  /// Optional button, built by the caller from the component kit.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.hasBoundedHeight ? constraints.maxHeight : 0,
          ),
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(tokens.space.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: CustomPaint(
                      size: const Size(96, 72),
                      painter: _EmptyStatePainter(
                        line: tokens.colors.checkboxBorder,
                        accent: tokens.colors.accent,
                        stroke: tokens.iconStroke,
                      ),
                    ),
                  ),
                  SizedBox(height: tokens.space.md),
                  Text(
                    title ??
                        AppLocalizations.of(context).emptyStateDefaultTitle,
                    style: tokens.typography.bodyStrong,
                    textAlign: TextAlign.center,
                  ),
                  if (message != null) ...[
                    SizedBox(height: tokens.space.xxs),
                    Text(
                      message!,
                      style: tokens.typography.meta,
                      textAlign: TextAlign.center,
                    ),
                  ],
                  if (action != null) ...[
                    SizedBox(height: tokens.space.md),
                    action!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A list drawn in thin lines: three rows, the first one checked.
class _EmptyStatePainter extends CustomPainter {
  const new({required this.line, required this.accent, required this.stroke});

  final Color line;
  final Color accent;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = line;
    final rowHeight = size.height / 3;
    for (var i = 0; i < 3; i++) {
      final y = rowHeight * i + rowHeight / 2;
      final center = Offset(12, y);
      canvas
        ..drawCircle(center, 8, paint)
        ..drawLine(Offset(32, y), Offset(size.width - (i * 14), y), paint);
    }
    final check = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = accent;
    final y0 = rowHeight / 2;
    canvas.drawPath(
      Path()
        ..moveTo(8, y0)
        ..lineTo(11, y0 + 3)
        ..lineTo(16, y0 - 3),
      check,
    );
  }

  @override
  bool shouldRepaint(_EmptyStatePainter old) =>
      old.line != line || old.accent != accent || old.stroke != stroke;
}

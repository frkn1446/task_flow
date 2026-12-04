import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';

/// A short burst of confetti over the whole screen (ROADMAP 3.5.6); it
/// removes itself when the animation ends. Pieces and their fall are fixed
/// by [seed], so a test can repeat it.
void showConfetti(BuildContext context, {int seed = 7}) {
  // No effect when the system asks for reduced motion.
  if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return;
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => IgnorePointer(
      child: ConfettiBurst(seed: seed, onDone: () => entry.remove()),
    ),
  );
  overlay.insert(entry);
}

/// The animated burst itself.
class ConfettiBurst extends StatefulWidget {
  const new({required this.onDone, this.seed = 7, super.key});

  final VoidCallback onDone;
  final int seed;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1800),
        )
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed) widget.onDone();
        })
        ..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.tokens.projectPalette;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => CustomPaint(
        key: const ValueKey('confetti'),
        size: Size.infinite,
        painter: _ConfettiPainter(
          t: _controller.value,
          seed: widget.seed,
          colors: palette,
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  const new({required this.t, required this.seed, required this.colors});

  final double t;
  final int seed;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);
    for (var i = 0; i < 60; i++) {
      final x0 = random.nextDouble();
      final drift = (random.nextDouble() - 0.5) * 0.3;
      final speed = 0.6 + random.nextDouble() * 0.6;
      final spin = random.nextDouble() * math.pi * 4;
      final color = colors[i % colors.length];
      final y = -0.05 + t * speed * 1.2;
      if (y > 1.05) continue;
      final x = (x0 + drift * t) * size.width;
      canvas
        ..save()
        ..translate(x, y * size.height)
        ..rotate(spin * t)
        ..drawRect(
          const Rect.fromLTWH(-4, -2, 8, 4),
          Paint()..color = color.withValues(alpha: (1 - t * 0.6).clamp(0, 1)),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}

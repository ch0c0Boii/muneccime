import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// A silver moon showing the lit part for [cycleFraction]
/// (0 = new, 0.25 = first quarter, 0.5 = full, 0.75 = last quarter).
class MoonGlyph extends StatelessWidget {
  const MoonGlyph({super.key, required this.cycleFraction, this.size = 56});

  final double cycleFraction;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _MoonPainter(cycleFraction)),
    );
  }
}

class _MoonPainter extends CustomPainter {
  _MoonPainter(this.fraction);

  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final center = Offset(r, r);
    final disc = Rect.fromCircle(center: center, radius: r);

    // Soft glow, then the dark side of the moon.
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..color = AppColors.lilac.withValues(alpha: 0.25)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.35),
    );
    canvas.drawCircle(center, r, Paint()..color = AppColors.plumHigh);

    // Lit share of the disc: 0 at new moon, 1 at full moon.
    final lit = (1 - cos(2 * pi * fraction)) / 2;
    if (lit > 0.01) {
      // Waxing: lit on the right. Waning: mirror it to the left.
      canvas.save();
      if (fraction > 0.5) {
        canvas
          ..translate(size.width, 0)
          ..scale(-1, 1);
      }
      final rightHalf = Path()
        ..moveTo(r, 0)
        ..arcTo(disc, -pi / 2, pi, false)
        ..close();
      // The shadow line is half of an ellipse; its width shrinks to 0
      // at the quarters and grows to the full disc at new / full moon.
      final terminator = Path()
        ..addOval(
          Rect.fromCenter(
            center: center,
            width: 2 * r * (1 - 2 * lit).abs(),
            height: 2 * r,
          ),
        );
      final shape = Path.combine(
        lit >= 0.5 ? PathOperation.union : PathOperation.difference,
        rightHalf,
        terminator,
      );
      canvas.drawPath(
        Path.combine(PathOperation.intersect, shape, Path()..addOval(disc)),
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.3, -0.3),
            colors: [Color(0xFFF4F1FA), AppColors.silver],
          ).createShader(disc),
      );
      canvas.restore();
    }

    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppColors.silver.withValues(alpha: 0.4),
    );
  }

  @override
  bool shouldRepaint(_MoonPainter old) => old.fraction != fraction;
}

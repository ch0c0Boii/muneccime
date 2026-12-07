import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// The back of every tarot card: deep plum, a silver double frame,
/// a crescent moon inside an eight-pointed star, and a few small stars.
/// Drawn in code, so it fits the app theme and needs no image file.
class CardBack extends StatelessWidget {
  const CardBack({super.key});

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(painter: _CardBackPainter(), child: SizedBox.expand());
}

class _CardBackPainter extends CustomPainter {
  const _CardBackPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final w = size.width;
    final center = rect.center;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFF3A2860), AppColors.night],
        ).createShader(rect),
    );

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = AppColors.silver.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.deflate(w * 0.06),
        Radius.circular(w * 0.05),
      ),
      line,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(w * 0.1), Radius.circular(w * 0.03)),
      line..color = AppColors.silver.withValues(alpha: 0.35),
    );

    // Eight-pointed star behind the moon.
    final star = Path();
    final outer = w * 0.3, inner = w * 0.12;
    for (var i = 0; i < 16; i++) {
      final radius = i.isEven ? outer : inner;
      final angle = -pi / 2 + i * pi / 8;
      final point = center + Offset(cos(angle), sin(angle)) * radius;
      i == 0
          ? star.moveTo(point.dx, point.dy)
          : star.lineTo(point.dx, point.dy);
    }
    star.close();
    canvas.drawPath(
      star,
      Paint()..color = AppColors.lilac.withValues(alpha: 0.18),
    );
    canvas.drawPath(
      star,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = AppColors.lilac.withValues(alpha: 0.6),
    );

    // Crescent: a silver disc with a smaller dark disc cut out of it.
    final moonR = w * 0.13;
    final crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: center, radius: moonR)),
      Path()..addOval(
        Rect.fromCircle(
          center: center + Offset(moonR * 0.45, -moonR * 0.15),
          radius: moonR * 0.85,
        ),
      ),
    );
    canvas.drawPath(crescent, Paint()..color = AppColors.silver);

    // Small stars in the corners of the inner frame.
    final dot = Paint()..color = AppColors.silver.withValues(alpha: 0.8);
    final inset = w * 0.2;
    for (final corner in [
      Offset(inset, inset),
      Offset(w - inset, inset),
      Offset(inset, size.height - inset),
      Offset(w - inset, size.height - inset),
      Offset(w / 2, inset * 0.95),
      Offset(w / 2, size.height - inset * 0.95),
    ]) {
      canvas.drawCircle(corner, w * 0.018, dot);
    }
  }

  @override
  bool shouldRepaint(_CardBackPainter oldDelegate) => false;
}

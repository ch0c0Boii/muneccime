import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Night sky behind every page: a soft purple gradient with still stars.
/// The stars come from a fixed seed, so every page shows the same sky
/// and nothing jumps during page transitions.
class StarryBackground extends StatelessWidget {
  const StarryBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _SkyPainter(),
      // The sky never changes, so it is drawn once and reused.
      child: child,
    );
  }
}

class _Star {
  const _Star(this.x, this.y, this.radius, this.alpha, this.tinted);

  /// Position as a fraction of the width / height (0..1).
  final double x, y;
  final double radius, alpha;

  /// A few stars are lilac instead of white.
  final bool tinted;
}

final List<_Star> _stars = () {
  final random = Random(2026);
  return [
    for (var i = 0; i < 150; i++)
      _Star(
        random.nextDouble(),
        random.nextDouble(),
        0.3 + random.nextDouble() * random.nextDouble() * 1.4,
        0.2 + random.nextDouble() * 0.6,
        random.nextDouble() < 0.18,
      ),
  ];
}();

class _SkyPainter extends CustomPainter {
  const _SkyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.night, Color(0xFF1D1133), Color(0xFF241540)],
        ).createShader(rect),
    );

    // A faint moonlit haze in the upper right corner.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.8, -0.9),
          radius: 0.9,
          colors: [
            AppColors.lilac.withValues(alpha: 0.10),
            AppColors.lilac.withValues(alpha: 0),
          ],
        ).createShader(rect),
    );

    final dot = Paint();
    final halo = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    for (final star in _stars) {
      final center = Offset(star.x * size.width, star.y * size.height);
      final color = star.tinted ? AppColors.lilac : AppColors.silver;
      // Only the bigger stars get a soft glow around them.
      if (star.radius > 1.1) {
        halo.color = color.withValues(alpha: star.alpha * 0.5);
        canvas.drawCircle(center, star.radius * 3, halo);
      }
      dot.color = color.withValues(alpha: star.alpha);
      canvas.drawCircle(center, star.radius, dot);
    }
  }

  @override
  bool shouldRepaint(_SkyPainter oldDelegate) => false;
}

/// Wraps every page in [StarryBackground]. The page animation itself is
/// left to Android's default (predictive back), only the sky is added.
class StarryPageTransitionsBuilder extends PageTransitionsBuilder {
  const StarryPageTransitionsBuilder();

  static const _inner = PredictiveBackPageTransitionsBuilder();

  @override
  Duration get transitionDuration => _inner.transitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      _inner.delegatedTransition;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _inner.buildTransitions(
    route,
    context,
    animation,
    secondaryAnimation,
    RepaintBoundary(child: StarryBackground(child: child)),
  );
}

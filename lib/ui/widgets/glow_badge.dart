import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// A round, softly glowing medallion with a thin silver ring.
/// Holds a zodiac symbol or an icon.
class GlowBadge extends StatelessWidget {
  const GlowBadge({super.key, required this.size, required this.child});

  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.3, -0.4),
          colors: [AppColors.plumHigh, AppColors.plum],
        ),
        border: Border.all(
          color: AppColors.silver.withValues(alpha: 0.55),
          width: size > 80 ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.lilac.withValues(alpha: 0.22),
            blurRadius: size * 0.35,
          ),
        ],
      ),
      child: child,
    );
  }
}

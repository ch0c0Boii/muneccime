import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme.dart';

/// Decorative font for the app name only (Cinzel Decorative, SIL Open
/// Font License, see assets/fonts/). Its capitals have swashes and its
/// lowercase letters are small capitals, so the big M and E of
/// "MüneccimE" stand out by themselves.
const wordmarkFont = 'CinzelDecorative';

/// The app name as a logo: silver-to-lilac letters with a soft glow,
/// between two small four-pointed stars. The closing capital E is set a
/// little larger, as in the name. Shrinks to fit narrow screens.
class AppWordmark extends StatelessWidget {
  const AppWordmark({super.key, this.fontSize = 22});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final name = AppLocalizations.of(context).appTitle;
    final sparkle = _Sparkle(size: fontSize * 0.55);

    final style = TextStyle(
      fontFamily: wordmarkFont,
      fontWeight: FontWeight.w700,
      fontSize: fontSize,
      letterSpacing: fontSize * 0.06,
      height: 1.1,
      color: Colors.white, // replaced by the gradient
      shadows: [
        Shadow(
          color: AppColors.lilac.withValues(alpha: 0.55),
          blurRadius: fontSize * 0.5,
        ),
      ],
    );
    // "MüneccimE": everything but the last letter, then the big E.
    final head = name.substring(0, name.length - 1);
    final tail = name.substring(name.length - 1);

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          sparkle,
          SizedBox(width: fontSize * 0.4),
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) => const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.silver, AppColors.lilac, AppColors.silver],
              stops: [0, 0.55, 1],
            ).createShader(bounds),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: head),
                  TextSpan(
                    text: tail,
                    style: TextStyle(fontSize: fontSize * 1.25),
                  ),
                ],
              ),
              maxLines: 1,
              style: style,
            ),
          ),
          SizedBox(width: fontSize * 0.4),
          sparkle,
        ],
      ),
    );
  }
}

/// A small four-pointed star, drawn (not a font glyph), so it looks the
/// same on every phone.
class _Sparkle extends StatelessWidget {
  const _Sparkle({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _SparklePainter());
}

class _SparklePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final outer = size.width / 2;
    final inner = outer * 0.22;
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final r = i.isEven ? outer : inner;
      final a = -math.pi / 2 + i * math.pi / 4;
      final p = c + Offset(math.cos(a) * r, math.sin(a) * r);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = AppColors.lilac.withValues(alpha: 0.5)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, outer * 0.35),
      )
      ..drawPath(path, Paint()..color = AppColors.silver);
  }

  @override
  bool shouldRepaint(_SparklePainter oldDelegate) => false;
}

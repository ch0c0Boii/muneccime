import 'package:material_ui/material_ui.dart';

import '../../domain/zodiac.dart';
import '../theme.dart';
import '../widgets/glow_badge.dart';
import 'zodiac_names.dart';

/// The sign's symbol in a glowing silver medallion.
class ZodiacBadge extends StatelessWidget {
  const ZodiacBadge(this.sign, {super.key, this.size = 64});

  final ZodiacSign sign;
  final double size;

  @override
  Widget build(BuildContext context) {
    return GlowBadge(
      size: size,
      child: Text(
        zodiacSymbol(sign),
        style: TextStyle(
          fontFamily: zodiacSymbolFont,
          fontSize: size * 0.5,
          height: 1,
          color: AppColors.silver,
        ),
      ),
    );
  }
}

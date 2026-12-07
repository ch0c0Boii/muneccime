import '../../domain/zodiac.dart';
import '../../l10n/app_localizations.dart';

/// Translated sign name.
String zodiacName(AppLocalizations l, ZodiacSign sign) => switch (sign) {
  ZodiacSign.aries => l.signAries,
  ZodiacSign.taurus => l.signTaurus,
  ZodiacSign.gemini => l.signGemini,
  ZodiacSign.cancer => l.signCancer,
  ZodiacSign.leo => l.signLeo,
  ZodiacSign.virgo => l.signVirgo,
  ZodiacSign.libra => l.signLibra,
  ZodiacSign.scorpio => l.signScorpio,
  ZodiacSign.sagittarius => l.signSagittarius,
  ZodiacSign.capricorn => l.signCapricorn,
  ZodiacSign.aquarius => l.signAquarius,
  ZodiacSign.pisces => l.signPisces,
};

/// Zodiac symbol (♈ ... ♓), in the same order as [ZodiacSign].
/// The trailing U+FE0E asks for the plain line drawing, not the emoji.
/// Show it with `fontFamily: zodiacSymbolFont`.
String zodiacSymbol(ZodiacSign sign) =>
    '${String.fromCharCode(0x2648 + sign.index)}\uFE0E';

/// Bundled font with only the 12 zodiac symbols, cut from Noto Sans
/// Symbols (SIL Open Font License, see assets/fonts/). Android would
/// otherwise draw these symbols as coloured emoji.
const zodiacSymbolFont = 'ZodiacSymbols';

/// Translated element name.
String elementName(AppLocalizations l, ZodiacElement element) =>
    switch (element) {
      ZodiacElement.fire => l.elementFire,
      ZodiacElement.earth => l.elementEarth,
      ZodiacElement.air => l.elementAir,
      ZodiacElement.water => l.elementWater,
    };

import 'zodiac.dart';

/// Key of the element pair for two signs, e.g. 'fire-water'.
/// Order-independent: the element that comes first in [ZodiacElement]
/// is written first, so there are exactly 10 keys.
String elementPairKey(ZodiacSign a, ZodiacSign b) {
  final pair = [a.element, b.element]..sort((x, y) => x.index - y.index);
  return '${pair[0].name}-${pair[1].name}';
}

/// Classic astrology: same element and the "partner" elements
/// (fire + air, earth + water) get along; the rest take more effort.
const _base = {
  'fire-fire': 82,
  'earth-earth': 82,
  'air-air': 82,
  'water-water': 82,
  'fire-air': 88,
  'earth-water': 88,
  'air-water': 60,
  'fire-earth': 55,
  'earth-air': 50,
  'fire-water': 42,
};

/// Love/friendship match of two signs, 0-100.
/// The element pair gives the base; a small, fixed nudge (-3..+3) makes
/// signs of the same pair differ a little. The result is the same
/// whichever sign comes first.
int compatibilityScore(ZodiacSign a, ZodiacSign b) {
  final nudge = (a.index * b.index + a.index + b.index) % 7 - 3;
  return (_base[elementPairKey(a, b)]! + nudge).clamp(0, 100);
}

/// Key of a sign pair, e.g. 'aries-libra'. Order-independent: the sign
/// that comes first in the zodiac is written first.
String signPairKey(ZodiacSign a, ZodiacSign b) {
  final pair = [a, b]..sort((x, y) => x.index - y.index);
  return '${pair[0].name}-${pair[1].name}';
}

/// The sign across the zodiac wheel (six signs away).
ZodiacSign oppositeSign(ZodiacSign sign) =>
    ZodiacSign.values[(sign.index + 6) % 12];

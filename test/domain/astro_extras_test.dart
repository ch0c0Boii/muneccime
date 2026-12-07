import 'package:flutter_test/flutter_test.dart';

import 'package:horoscopeagalar/domain/compatibility.dart';
import 'package:horoscopeagalar/domain/moon_phase.dart';
import 'package:horoscopeagalar/domain/zodiac.dart';

void main() {
  group('sign facts', () {
    test('elements go fire, earth, air, water around the zodiac', () {
      expect(ZodiacSign.aries.element, ZodiacElement.fire);
      expect(ZodiacSign.taurus.element, ZodiacElement.earth);
      expect(ZodiacSign.gemini.element, ZodiacElement.air);
      expect(ZodiacSign.cancer.element, ZodiacElement.water);
      expect(ZodiacSign.sagittarius.element, ZodiacElement.fire);
      expect(ZodiacSign.pisces.element, ZodiacElement.water);
    });

    test('date ranges match findZodiac on both edges', () {
      expect(ZodiacSign.aries.firstDay, (month: 3, day: 21));
      expect(ZodiacSign.aries.lastDay, (month: 4, day: 19));
      expect(ZodiacSign.capricorn.firstDay, (month: 12, day: 22));
      expect(ZodiacSign.capricorn.lastDay, (month: 1, day: 19));
      expect(ZodiacSign.pisces.lastDay, (month: 3, day: 20));
      for (final sign in ZodiacSign.values) {
        final first = sign.firstDay, last = sign.lastDay;
        expect(findZodiac(DateTime(2001, first.month, first.day)), sign);
        expect(findZodiac(DateTime(2001, last.month, last.day)), sign);
      }
    });
  });

  group('compatibility', () {
    test('is the same whichever sign comes first, and stays in 0-100', () {
      for (final a in ZodiacSign.values) {
        for (final b in ZodiacSign.values) {
          final score = compatibilityScore(a, b);
          expect(score, compatibilityScore(b, a));
          expect(score, inInclusiveRange(0, 100));
          expect(elementPairKey(a, b), elementPairKey(b, a));
        }
      }
    });

    test('harmonious elements always score above challenging ones', () {
      bool harmonious(ZodiacSign a, ZodiacSign b) {
        final pair = {a.element, b.element};
        return pair.length == 1 ||
            pair.containsAll([ZodiacElement.fire, ZodiacElement.air]) ||
            pair.containsAll([ZodiacElement.earth, ZodiacElement.water]);
      }

      final good = <int>[], hard = <int>[];
      for (final a in ZodiacSign.values) {
        for (final b in ZodiacSign.values) {
          (harmonious(a, b) ? good : hard).add(compatibilityScore(a, b));
        }
      }
      expect(good.reduce((x, y) => x < y ? x : y),
          greaterThan(hard.reduce((x, y) => x > y ? x : y)));
    });

    test('there are exactly 10 element pairs', () {
      final keys = {
        for (final a in ZodiacSign.values)
          for (final b in ZodiacSign.values) elementPairKey(a, b),
      };
      expect(keys, hasLength(10));
      expect(elementPairKey(ZodiacSign.pisces, ZodiacSign.leo), 'fire-water');
    });
  });

  group('special pairs', () {
    test('pair key does not depend on order', () {
      expect(signPairKey(ZodiacSign.libra, ZodiacSign.aries), 'aries-libra');
      expect(signPairKey(ZodiacSign.aries, ZodiacSign.libra), 'aries-libra');
      expect(signPairKey(ZodiacSign.leo, ZodiacSign.leo), 'leo-leo');
    });

    test('opposite signs are six apart', () {
      expect(oppositeSign(ZodiacSign.aries), ZodiacSign.libra);
      expect(oppositeSign(ZodiacSign.pisces), ZodiacSign.virgo);
    });
  });

  group('moon phase', () {
    // Real moments (UTC) from published lunar calendars.
    test('known new, quarter and full moons', () {
      expect(moonPhaseOf(DateTime.utc(2024, 4, 8, 18, 21)), MoonPhase.newMoon);
      expect(moonPhaseOf(DateTime.utc(2024, 4, 15, 19, 13)),
          MoonPhase.firstQuarter);
      expect(
          moonPhaseOf(DateTime.utc(2024, 4, 23, 23, 49)), MoonPhase.fullMoon);
      expect(moonPhaseOf(DateTime.utc(2024, 5, 1, 11, 27)),
          MoonPhase.lastQuarter);
      expect(moonPhaseOf(DateTime.utc(2026, 1, 3, 10, 3)), MoonPhase.fullMoon);
    });

    test('in between, the waxing and waning phases follow in order', () {
      expect(moonPhaseOf(DateTime.utc(2024, 4, 11, 19)),
          MoonPhase.waxingCrescent);
      expect(moonPhaseOf(DateTime.utc(2024, 4, 19, 21)),
          MoonPhase.waxingGibbous);
      expect(moonPhaseOf(DateTime.utc(2024, 4, 27, 17)),
          MoonPhase.waningGibbous);
      expect(moonPhaseOf(DateTime.utc(2024, 5, 4, 23)),
          MoonPhase.waningCrescent);
    });

    test('cycle fraction is 0 at new moon and 0.5 at full moon', () {
      expect(moonCycleFraction(DateTime.utc(2024, 4, 8, 18, 21)),
          anyOf(lessThan(0.03), greaterThan(0.97)));
      expect(moonCycleFraction(DateTime.utc(2024, 4, 23, 23, 49)),
          closeTo(0.5, 0.03));
    });
  });
}

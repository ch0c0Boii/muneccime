import 'package:flutter_test/flutter_test.dart';

import 'package:horoscopeagalar/domain/zodiac.dart';

void main() {
  // First and last day of every sign: (month, day, expected sign).
  // Year 2001 is not a leap year; the year must not change the result.
  const boundaries = [
    (3, 21, ZodiacSign.aries),
    (4, 19, ZodiacSign.aries),
    (4, 20, ZodiacSign.taurus),
    (5, 20, ZodiacSign.taurus),
    (5, 21, ZodiacSign.gemini),
    (6, 20, ZodiacSign.gemini),
    (6, 21, ZodiacSign.cancer),
    (7, 22, ZodiacSign.cancer),
    (7, 23, ZodiacSign.leo),
    (8, 22, ZodiacSign.leo),
    (8, 23, ZodiacSign.virgo),
    (9, 22, ZodiacSign.virgo),
    (9, 23, ZodiacSign.libra),
    (10, 22, ZodiacSign.libra),
    (10, 23, ZodiacSign.scorpio),
    (11, 21, ZodiacSign.scorpio),
    (11, 22, ZodiacSign.sagittarius),
    (12, 21, ZodiacSign.sagittarius),
    (12, 22, ZodiacSign.capricorn),
    (1, 19, ZodiacSign.capricorn),
    (1, 20, ZodiacSign.aquarius),
    (2, 18, ZodiacSign.aquarius),
    (2, 19, ZodiacSign.pisces),
    (3, 20, ZodiacSign.pisces),
  ];

  group('findZodiac boundary days', () {
    for (final (month, day, expected) in boundaries) {
      test('$day/$month is ${expected.name}', () {
        expect(findZodiac(DateTime(2001, month, day)), expected);
      });
    }
  });

  group('findZodiac special dates', () {
    test('29 February (leap day) is pisces', () {
      expect(findZodiac(DateTime(2000, 2, 29)), ZodiacSign.pisces);
    });

    test('year change: 31 Dec and 1 Jan are both capricorn', () {
      expect(findZodiac(DateTime(2024, 12, 31)), ZodiacSign.capricorn);
      expect(findZodiac(DateTime(2025, 1, 1)), ZodiacSign.capricorn);
    });

    test('time of day does not matter', () {
      expect(findZodiac(DateTime(2001, 3, 20, 23, 59)), ZodiacSign.pisces);
      expect(findZodiac(DateTime(2001, 3, 21, 0, 0)), ZodiacSign.aries);
    });
  });
}

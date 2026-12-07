import 'package:flutter_test/flutter_test.dart';

import 'package:horoscopeagalar/domain/daily_index.dart';
import 'package:horoscopeagalar/domain/zodiac.dart';

void main() {
  test('same sign and same day give the same index at any hour', () {
    final morning = dailyIndex(
      sign: ZodiacSign.leo,
      date: DateTime(2026, 6, 15, 0, 1),
      poolSize: 30,
    );
    final night = dailyIndex(
      sign: ZodiacSign.leo,
      date: DateTime(2026, 6, 15, 23, 59),
      poolSize: 30,
    );
    expect(night, morning);
  });

  test('consecutive days never repeat for 400 days (incl. new year)', () {
    // 400 days starting 1 Jan 2026 crosses 31 Dec 2026 -> 1 Jan 2027.
    for (final sign in ZodiacSign.values) {
      var day = DateTime(2026, 1, 1);
      for (var i = 0; i < 400; i++) {
        final next = DateTime(day.year, day.month, day.day + 1);
        final today = dailyIndex(sign: sign, date: day, poolSize: 30);
        final tomorrow = dailyIndex(sign: sign, date: next, poolSize: 30);
        expect(tomorrow, isNot(today), reason: '${sign.name} on $day');
        day = next;
      }
    }
  });

  test('different signs can get different texts on the same day', () {
    final date = DateTime(2026, 3, 10);
    final indexes = {
      for (final sign in ZodiacSign.values)
        dailyIndex(sign: sign, date: date, poolSize: 30),
    };
    expect(indexes.length, greaterThan(1));
  });

  test('aries on 1 Jan 2026 is index 0', () {
    expect(
      dailyIndex(
        sign: ZodiacSign.aries,
        date: DateTime(2026, 1, 1),
        poolSize: 30,
      ),
      0,
    );
  });

  test('result is always in 0..poolSize-1, also before 2026', () {
    for (final sign in ZodiacSign.values) {
      for (final date in [DateTime(2025, 12, 31), DateTime(1990, 5, 5)]) {
        final index = dailyIndex(sign: sign, date: date, poolSize: 30);
        expect(index, inInclusiveRange(0, 29));
      }
    }
  });
}

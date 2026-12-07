/// The 12 western (tropical) zodiac signs.
///
/// The order matters: `index` (0-11) is used by the daily horoscope
/// calculation, so do not reorder.
enum ZodiacSign {
  aries,
  taurus,
  gemini,
  cancer,
  leo,
  virgo,
  libra,
  scorpio,
  sagittarius,
  capricorn,
  aquarius,
  pisces,
}

// First day of each sign, in calendar order (January -> December).
// A date is written as month * 100 + day, e.g. 21 March -> 321,
// so comparing these numbers is the same as comparing calendar days.
const _signStarts = [
  (120, ZodiacSign.aquarius),
  (219, ZodiacSign.pisces),
  (321, ZodiacSign.aries),
  (420, ZodiacSign.taurus),
  (521, ZodiacSign.gemini),
  (621, ZodiacSign.cancer),
  (723, ZodiacSign.leo),
  (823, ZodiacSign.virgo),
  (923, ZodiacSign.libra),
  (1023, ZodiacSign.scorpio),
  (1122, ZodiacSign.sagittarius),
  (1222, ZodiacSign.capricorn),
];

/// Returns the zodiac sign for [birthDate]. Only month and day matter.
ZodiacSign findZodiac(DateTime birthDate) {
  final monthDay = birthDate.month * 100 + birthDate.day;

  // 1-19 January is before every start in the list, so it stays capricorn.
  var sign = ZodiacSign.capricorn;
  for (final (start, startSign) in _signStarts) {
    if (monthDay >= start) {
      sign = startSign;
    }
  }
  return sign;
}

/// The four classical elements. Signs cycle through them in this order.
enum ZodiacElement { fire, earth, air, water }

/// A day of the year without a year, e.g. (month: 3, day: 21).
typedef MonthDay = ({int month, int day});

extension ZodiacSignFacts on ZodiacSign {
  /// Aries fire, Taurus earth, Gemini air, Cancer water, then again.
  ZodiacElement get element => ZodiacElement.values[index % 4];

  /// First day of the sign (same table as [findZodiac]).
  MonthDay get firstDay {
    final start = _signStarts.firstWhere((s) => s.$2 == this).$1;
    return (month: start ~/ 100, day: start % 100);
  }

  /// Last day of the sign: the day before the next sign starts.
  MonthDay get lastDay {
    final i = _signStarts.indexWhere((s) => s.$2 == this);
    final next = _signStarts[(i + 1) % _signStarts.length].$1;
    // 2001 is not a leap year, so the day before 1 March is 28 February.
    final day = DateTime(2001, next ~/ 100, next % 100)
        .subtract(const Duration(days: 1));
    return (month: day.month, day: day.day);
  }
}

import 'zodiac.dart';

/// Day 0 of the daily horoscope rotation.
final _epoch = DateTime.utc(2026, 1, 1);

/// Each sign starts at a different place in its text pool.
const _signOffset = 7;

/// Picks which text of a pool of [poolSize] texts is shown for [sign]
/// on the local calendar day of [date]. Result is in `0..poolSize-1`.
///
/// Everyone sees the same text for the same sign on the same day, and
/// with `poolSize >= 2` two consecutive days never get the same text.
int dailyIndex({
  required ZodiacSign sign,
  required DateTime date,
  required int poolSize,
}) {
  if (poolSize <= 0) {
    throw ArgumentError.value(poolSize, 'poolSize', 'must be positive');
  }

  // Rebuild the date in UTC from its local year/month/day. This throws away
  // the hour and the time zone, so daylight saving can't shift the count.
  final day = DateTime.utc(date.year, date.month, date.day);
  final daysSinceEpoch = day.difference(_epoch).inDays;

  // In Dart, `%` with a positive right side is never negative,
  // so dates before 2026 (negative day counts) are also safe.
  return (daysSinceEpoch + sign.index * _signOffset) % poolSize;
}

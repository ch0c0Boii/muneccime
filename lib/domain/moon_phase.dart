/// The eight phases of the moon, in the order they follow each other.
enum MoonPhase {
  newMoon,
  waxingCrescent,
  firstQuarter,
  waxingGibbous,
  fullMoon,
  waningGibbous,
  lastQuarter,
  waningCrescent,
}

/// Average length of one moon cycle (new moon to new moon), in days.
const _synodicMonth = 29.530588853;

/// A known new moon: 6 January 2000, 18:14 UTC.
final _knownNewMoon = DateTime.utc(2000, 1, 6, 18, 14);

/// How far the moon is into its cycle at [time]: 0 = new moon,
/// 0.5 = full moon, close to 1 = just before the next new moon.
/// Uses the average cycle, so it can be off by up to about a day,
/// which is fine for showing one of eight phases.
double moonCycleFraction(DateTime time) {
  final days =
      time.toUtc().difference(_knownNewMoon).inMinutes / Duration.minutesPerDay;
  final fraction = (days / _synodicMonth) % 1;
  return fraction < 0 ? fraction + 1 : fraction;
}

/// The phase at [time]: each phase covers one eighth of the cycle,
/// centred on its exact moment (e.g. full moon = 0.5 ± 1/16).
MoonPhase moonPhaseOf(DateTime time) =>
    moonPhaseForFraction(moonCycleFraction(time));

/// The phase for a cycle fraction from [moonCycleFraction].
MoonPhase moonPhaseForFraction(double fraction) =>
    MoonPhase.values[(fraction * 8 + 0.5).floor() % 8];

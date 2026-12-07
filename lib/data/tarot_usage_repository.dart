/// Thrown when today's tarot readings are used up.
class DailyLimitReached implements Exception {
  const DailyLimitReached();
}

/// Counts how many tarot readings a user has drawn on a given day.
/// [day] is the local calendar day as 'yyyy-mm-dd'.
abstract class TarotUsageRepository {
  /// How many readings were used on [day], updating live.
  Stream<int> watchUsed(String uid, {required String day});

  /// Uses one reading on [day] and returns the new count.
  /// Throws [DailyLimitReached] when [limit] is already reached.
  Future<int> use(String uid, {required String day, required int limit});
}

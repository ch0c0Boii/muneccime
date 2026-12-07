import '../domain/saved_reading.dart';

/// Saved tarot readings of a user (`users/{uid}/readings/{id}`).
abstract class ReadingsRepository {
  /// All readings of [uid], newest first. Updates live.
  Stream<List<SavedReading>> watch(String uid);

  /// Writes [r] under its own id, so saving the same reading twice
  /// still leaves one record.
  Future<void> save(String uid, SavedReading r);

  Future<void> delete(String uid, String id);

  /// Used when the account is deleted (Task 8).
  Future<void> deleteAll(String uid);
}

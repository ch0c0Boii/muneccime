import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/saved_reading.dart';
import '../domain/tarot_draw.dart';
import 'readings_repository.dart';

/// Stores readings at `users/{uid}/readings/{id}` as
/// `{createdAt: Timestamp, cards: [{cardId, position}]}`.
class FirestoreReadingsRepository implements ReadingsRepository {
  FirestoreReadingsRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _readings(String uid) =>
      _firestore.collection('users/$uid/readings');

  @override
  Stream<List<SavedReading>> watch(String uid) =>
      _readings(uid)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snap) => [for (final doc in snap.docs) _fromDoc(doc)]);

  @override
  Future<void> save(String uid, SavedReading r) =>
      // set() on a fixed id: saving again overwrites, never duplicates.
      _readings(uid).doc(r.id).set({
        'createdAt': Timestamp.fromDate(r.createdAt),
        'cards': [
          for (final card in r.cards)
            {'cardId': card.cardId, 'position': card.position},
        ],
      });

  @override
  Future<void> delete(String uid, String id) => _readings(uid).doc(id).delete();

  @override
  Future<void> deleteAll(String uid) async {
    final docs = (await _readings(uid).get()).docs;
    // A batch holds at most 500 writes.
    for (var start = 0; start < docs.length; start += 500) {
      final batch = _firestore.batch();
      for (final doc in docs.skip(start).take(500)) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }

  static SavedReading _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return SavedReading(
      id: doc.id,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      cards: [
        for (final card in data['cards'] as List)
          DrawnCard(
            cardId: (card as Map)['cardId'] as int,
            position: card['position'] as String?,
          ),
      ],
    );
  }
}

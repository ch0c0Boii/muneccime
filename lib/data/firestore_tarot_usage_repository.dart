import 'package:cloud_firestore/cloud_firestore.dart';

import 'tarot_usage_repository.dart';

/// Keeps the count in the user's own document, as
/// `tarotUsage: {day: 'yyyy-mm-dd', count: n}`. Only today matters, so an
/// older day simply counts as zero. Being part of `users/{uid}`, it is
/// covered by the existing rules and removed with the account.
class FirestoreTarotUsageRepository implements TarotUsageRepository {
  FirestoreTarotUsageRepository(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _user(String uid) =>
      _firestore.collection('users').doc(uid);

  static int _countOn(Map<String, dynamic>? data, String day) {
    final usage = data?['tarotUsage'];
    if (usage is! Map || usage['day'] != day) return 0;
    return (usage['count'] as num?)?.toInt() ?? 0;
  }

  @override
  Stream<int> watchUsed(String uid, {required String day}) =>
      _user(uid).snapshots().map((s) => _countOn(s.data(), day));

  @override
  Future<int> use(String uid, {required String day, required int limit}) {
    // A transaction, so two quick taps (or two phones) cannot both take
    // the last reading.
    return _firestore.runTransaction((tx) async {
      final snapshot = await tx.get(_user(uid));
      final used = _countOn(snapshot.data(), day);
      if (used >= limit) throw const DailyLimitReached();
      final usage = {'day': day, 'count': used + 1};
      // update() touches only this field and keeps the profile as it is.
      if (snapshot.exists) {
        tx.update(_user(uid), {'tarotUsage': usage});
      } else {
        tx.set(_user(uid), {'tarotUsage': usage});
      }
      return used + 1;
    });
  }
}

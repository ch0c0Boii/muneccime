import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:horoscopeagalar/data/firestore_tarot_usage_repository.dart';
import 'package:horoscopeagalar/data/tarot_usage_repository.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreTarotUsageRepository repo;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    repo = FirestoreTarotUsageRepository(firestore);
    // The profile document already exists after sign-up.
    await firestore.doc('users/u1').set({'fullName': 'Deniz'});
  });

  test(
    'each draw uses one of the 3 daily readings, the 4th is refused',
    () async {
      expect(await repo.use('u1', day: '2026-12-04', limit: 3), 1);
      expect(await repo.use('u1', day: '2026-12-04', limit: 3), 2);
      expect(await repo.use('u1', day: '2026-12-04', limit: 3), 3);
      await expectLater(
        repo.use('u1', day: '2026-12-04', limit: 3),
        throwsA(isA<DailyLimitReached>()),
      );
      expect(await repo.watchUsed('u1', day: '2026-12-04').first, 3);
    },
  );

  test('a new day starts from zero again', () async {
    for (var i = 0; i < 3; i++) {
      await repo.use('u1', day: '2026-12-04', limit: 3);
    }
    expect(await repo.watchUsed('u1', day: '2026-12-05').first, 0);
    expect(await repo.use('u1', day: '2026-12-05', limit: 3), 1);
  });

  test('counting does not touch the profile fields', () async {
    await repo.use('u1', day: '2026-12-04', limit: 3);
    final doc = await firestore.doc('users/u1').get();
    expect(doc.data()!['fullName'], 'Deniz');
  });

  test('a user who never drew has used nothing', () async {
    expect(await repo.watchUsed('u1', day: '2026-12-04').first, 0);
  });
}

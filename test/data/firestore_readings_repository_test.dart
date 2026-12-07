import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:horoscopeagalar/data/firestore_readings_repository.dart';
import 'package:horoscopeagalar/domain/saved_reading.dart';
import 'package:horoscopeagalar/domain/tarot_draw.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreReadingsRepository repo;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repo = FirestoreReadingsRepository(firestore);
  });

  SavedReading reading(String id, DateTime at) => SavedReading(
    id: id,
    createdAt: at,
    cards: const [
      DrawnCard(cardId: 0, position: 'past'),
      DrawnCard(cardId: 13, position: 'present'),
      DrawnCard(cardId: 21, position: 'future'),
    ],
  );

  test('a saved reading comes back from watch with its cards', () async {
    await repo.save('u1', reading('r1', DateTime(2026, 3, 10, 9, 30)));

    final list = await repo.watch('u1').first;
    expect(list, hasLength(1));
    expect(list.single.id, 'r1');
    expect(list.single.createdAt, DateTime(2026, 3, 10, 9, 30));
    expect(list.single.cards, const [
      DrawnCard(cardId: 0, position: 'past'),
      DrawnCard(cardId: 13, position: 'present'),
      DrawnCard(cardId: 21, position: 'future'),
    ]);
  });

  test('one-card readings keep a null position', () async {
    await repo.save(
      'u1',
      SavedReading(
        id: 'r1',
        createdAt: DateTime(2026, 3, 10),
        cards: const [DrawnCard(cardId: 7)],
      ),
    );
    final list = await repo.watch('u1').first;
    expect(list.single.cards, const [DrawnCard(cardId: 7)]);
  });

  test('readings come newest first', () async {
    await repo.save('u1', reading('old', DateTime(2026, 1, 1)));
    await repo.save('u1', reading('new', DateTime(2026, 2, 1)));

    final list = await repo.watch('u1').first;
    expect(list.map((r) => r.id), ['new', 'old']);
  });

  test('saving the same reading twice leaves one record', () async {
    await repo.save('u1', reading('r1', DateTime(2026, 3, 10)));
    await repo.save('u1', reading('r1', DateTime(2026, 3, 10)));

    expect(await repo.watch('u1').first, hasLength(1));
  });

  test('delete removes only that reading', () async {
    await repo.save('u1', reading('r1', DateTime(2026, 1, 1)));
    await repo.save('u1', reading('r2', DateTime(2026, 2, 1)));

    await repo.delete('u1', 'r1');

    final list = await repo.watch('u1').first;
    expect(list.map((r) => r.id), ['r2']);
  });

  test('deleteAll removes every reading of that user', () async {
    for (var i = 0; i < 5; i++) {
      await repo.save('u1', reading('r$i', DateTime(2026, 1, i + 1)));
    }
    await repo.deleteAll('u1');

    expect(await repo.watch('u1').first, isEmpty);
  });

  test("another user's readings are not touched", () async {
    await repo.save('u1', reading('a', DateTime(2026, 1, 1)));
    await repo.save('u2', reading('b', DateTime(2026, 1, 1)));
    await repo.save('u2', reading('c', DateTime(2026, 1, 2)));

    await repo.delete('u1', 'b'); // id of u2's reading, but under u1
    await repo.deleteAll('u1');

    expect(await repo.watch('u1').first, isEmpty);
    final other = await repo.watch('u2').first;
    expect(other.map((r) => r.id), ['c', 'b']);
  });
}

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:horoscopeagalar/data/auth_repository.dart';
import 'package:horoscopeagalar/data/firebase_auth_repository.dart';
import 'package:horoscopeagalar/data/firestore_readings_repository.dart';

const correctPassword = 'secret123';

/// A mock user that checks the password on re-login and remembers
/// whether it was deleted (the plain mock does neither).
// A test double: it needs one changing field, so the lint is ignored here.
// ignore: must_be_immutable
class SpyUser extends MockUser {
  SpyUser() : super(uid: 'u1', email: 'ada@example.com');

  bool deleted = false;

  @override
  Future<UserCredential> reauthenticateWithCredential(
    AuthCredential? credential,
  ) async {
    final password = (credential as EmailAuthCredential).password;
    if (password != correctPassword) {
      throw FirebaseAuthException(code: 'wrong-password');
    }
    return super.reauthenticateWithCredential(credential);
  }

  @override
  Future<void> delete() async {
    deleted = true;
  }
}

void main() {
  late SpyUser user;
  late FakeFirebaseFirestore firestore;
  late FirebaseAuthRepository repo;

  setUp(() async {
    user = SpyUser();
    firestore = FakeFirebaseFirestore();
    final auth = MockFirebaseAuth(mockUser: user, signedIn: true);
    repo = FirebaseAuthRepository(
      auth: auth,
      firestore: firestore,
      readings: FirestoreReadingsRepository(firestore),
    );

    // u1 = the user being deleted, u2 = someone else.
    for (final uid in ['u1', 'u2']) {
      await firestore.doc('users/$uid').set({'fullName': uid});
      for (var i = 0; i < 3; i++) {
        await firestore.doc('users/$uid/readings/r$i').set({
          'createdAt': DateTime(2026, 1, i + 1),
          'cards': [],
        });
      }
    }
  });

  Future<int> readingCount(String uid) async =>
      (await firestore.collection('users/$uid/readings').get()).docs.length;

  test(
    'correct password: readings, profile and account are all deleted',
    () async {
      await repo.deleteAccount(password: correctPassword);

      expect(await readingCount('u1'), 0);
      expect((await firestore.doc('users/u1').get()).exists, isFalse);
      expect(user.deleted, isTrue);
    },
  );

  test('wrong password: AuthFailure and nothing is deleted', () async {
    await expectLater(
      repo.deleteAccount(password: 'wrong-one'),
      throwsA(
        isA<AuthFailure>().having(
          (f) => f.code,
          'code',
          AuthFailureCode.wrongCredentials,
        ),
      ),
    );

    expect(await readingCount('u1'), 3);
    expect((await firestore.doc('users/u1').get()).exists, isTrue);
    expect(user.deleted, isFalse);
  });

  test("another user's data is never touched", () async {
    await repo.deleteAccount(password: correctPassword);

    expect(await readingCount('u2'), 3);
    expect((await firestore.doc('users/u2').get()).exists, isTrue);
  });
}

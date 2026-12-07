import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:horoscopeagalar/data/auth_repository.dart';
import 'package:horoscopeagalar/data/firebase_auth_repository.dart';
import 'package:horoscopeagalar/data/firestore_readings_repository.dart';
import 'package:horoscopeagalar/domain/zodiac.dart';

void main() {
  late MockFirebaseAuth auth;
  late FakeFirebaseFirestore firestore;
  late FirebaseAuthRepository repo;

  setUp(() {
    auth = MockFirebaseAuth();
    firestore = FakeFirebaseFirestore();
    repo = FirebaseAuthRepository(
      auth: auth,
      firestore: firestore,
      readings: FirestoreReadingsRepository(firestore),
    );
  });

  Future<void> signUpWith(DateTime birthDate) => repo.signUp(
    fullName: 'Ada Yıldız',
    email: 'ada@example.com',
    password: 'secret123',
    birthDate: birthDate,
  );

  test('signUp writes users/{uid} with name, email and birth date', () async {
    await signUpWith(DateTime(2000, 8, 15));

    final uid = auth.currentUser!.uid;
    final doc = await firestore.doc('users/$uid').get();
    expect(doc.exists, isTrue);
    expect(doc['fullName'], 'Ada Yıldız');
    expect(doc['email'], 'ada@example.com');
    expect(doc['birthDate'], isNotNull);
  });

  test('profile() returns the new user with the right sign', () async {
    await signUpWith(DateTime(2000, 8, 15)); // 15 August -> Leo

    final profile = await repo.profile().firstWhere((p) => p != null);
    expect(profile!.fullName, 'Ada Yıldız');
    expect(profile.email, 'ada@example.com');
    expect(profile.birthDate, DateTime(2000, 8, 15));
    expect(profile.sign, ZodiacSign.leo);
  });

  test(
    'a birth date in the future is rejected and no account is made',
    () async {
      final tomorrow = DateTime.now().add(const Duration(days: 1));

      await expectLater(
        signUpWith(tomorrow),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.code,
            'code',
            AuthFailureCode.invalidBirthDate,
          ),
        ),
      );
      expect(auth.currentUser, isNull);
      expect((await firestore.collection('users').get()).docs, isEmpty);
    },
  );

  test('a birth date before 1900 is rejected and no account is made', () async {
    await expectLater(
      signUpWith(DateTime(1899, 12, 31)),
      throwsA(
        isA<AuthFailure>().having(
          (f) => f.code,
          'code',
          AuthFailureCode.invalidBirthDate,
        ),
      ),
    );
    expect(auth.currentUser, isNull);
    expect((await firestore.collection('users').get()).docs, isEmpty);
  });

  test('1 January 1900 and today are both accepted', () async {
    await signUpWith(DateTime(1900, 1, 1));
    expect(auth.currentUser, isNotNull);

    await repo.signOut();
    final now = DateTime.now();
    await repo.signUp(
      fullName: 'Bugün Doğan',
      email: 'today@example.com',
      password: 'secret123',
      birthDate: DateTime(now.year, now.month, now.day),
    );
    expect(auth.currentUser, isNotNull);
  });

  test('authState() follows sign-out', () async {
    await signUpWith(DateTime(2000, 8, 15));
    final uid = auth.currentUser!.uid;
    expect(await repo.authState().first, uid);

    await repo.signOut();
    expect(await repo.authState().first, isNull);
  });
}

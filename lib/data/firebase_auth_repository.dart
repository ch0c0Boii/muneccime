import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/user_profile.dart';
import 'auth_repository.dart';
import 'readings_repository.dart';

/// [AuthRepository] backed by Firebase Auth + Firestore.
/// Both are passed in, so tests can use fakes.
class FirebaseAuthRepository implements AuthRepository {
  // `this._auth` is still passed as `auth:` by callers.
  FirebaseAuthRepository({
    required this._auth,
    required this._firestore,
    required this._readings,
  });

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  /// Used by [deleteAccount] to remove the user's saved readings.
  final ReadingsRepository _readings;

  /// Earliest accepted birth date (inclusive).
  static final earliestBirthDate = DateTime(1900, 1, 1);

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.doc('users/$uid');

  @override
  Stream<String?> authState() => _rawAuthState().distinct();

  // Start with who is signed in right now, then follow the changes.
  // distinct() above drops the repeat when Firebase also reports the
  // current user on listen.
  Stream<String?> _rawAuthState() async* {
    yield _auth.currentUser?.uid;
    yield* _auth.authStateChanges().map((user) => user?.uid);
  }

  @override
  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
    required DateTime birthDate,
  }) async {
    // Checked BEFORE creating the account, so a bad date never leaves
    // a half-made account behind.
    final day = DateTime(birthDate.year, birthDate.month, birthDate.day);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (day.isBefore(earliestBirthDate) || day.isAfter(today)) {
      throw const AuthFailure(AuthFailureCode.invalidBirthDate);
    }

    final UserCredential credential;
    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_codeFor(e.code));
    }

    final user = credential.user!;
    try {
      await _userDoc(user.uid).set({
        'fullName': fullName.trim(),
        'email': email.trim(),
        // Stored as UTC midnight so the day never shifts with time zones.
        'birthDate': Timestamp.fromDate(
          DateTime.utc(birthDate.year, birthDate.month, birthDate.day),
        ),
      });
    } on FirebaseException catch (e) {
      // No profile = unusable account. Remove it (best effort) so the
      // user can simply try again with the same email.
      try {
        await user.delete();
      } catch (_) {}
      throw AuthFailure(_codeFor(e.code));
    }
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_codeFor(e.code));
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      // "No such user" is not shown: it would reveal who is registered.
      if (e.code == 'user-not-found') return;
      throw AuthFailure(_codeFor(e.code));
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Stream<UserProfile?> profile() {
    // Follows the signed-in user: when the user changes, stop listening
    // to the old user's document and start on the new one.
    late final StreamController<UserProfile?> controller;
    StreamSubscription<String?>? authSub;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? docSub;

    controller = StreamController<UserProfile?>(
      onListen: () {
        authSub = authState().listen((uid) {
          docSub?.cancel();
          docSub = null;
          if (uid == null) {
            controller.add(null);
            return;
          }
          docSub = _userDoc(uid).snapshots().listen((snap) {
            final data = snap.data();
            // Right after sign-up the document may not exist yet.
            controller.add(data == null ? null : _profileFrom(uid, data));
          }, onError: controller.addError);
        }, onError: controller.addError);
      },
      onCancel: () async {
        await docSub?.cancel();
        await authSub?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  Future<void> deleteAccount({required String password}) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw const AuthFailure(AuthFailureCode.unknown);
    }

    // 1. Password check. Firebase only deletes an account after a recent
    //    sign-in; this also stops someone holding an unlocked phone.
    //    If it fails, we stop here and nothing is deleted.
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: user.email!, password: password),
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_codeFor(e.code));
    }

    // 2-4. Data first, account last: while the account exists, the
    //      security rules still let us delete the data.
    try {
      await _readings.deleteAll(user.uid);
      await _userDoc(user.uid).delete();
      await user.delete();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_codeFor(e.code));
    } on FirebaseException catch (e) {
      throw AuthFailure(_codeFor(e.code));
    }
  }

  static UserProfile _profileFrom(String uid, Map<String, dynamic> data) {
    final utc = (data['birthDate'] as Timestamp).toDate().toUtc();
    return UserProfile(
      uid: uid,
      fullName: data['fullName'] as String,
      email: data['email'] as String,
      birthDate: DateTime(utc.year, utc.month, utc.day),
    );
  }

  /// Firebase error code -> our own code.
  static AuthFailureCode _codeFor(String firebaseCode) =>
      switch (firebaseCode) {
        'wrong-password' ||
        'user-not-found' ||
        'invalid-credential' ||
        'invalid-email' => AuthFailureCode.wrongCredentials,
        'email-already-in-use' => AuthFailureCode.emailInUse,
        'weak-password' => AuthFailureCode.weakPassword,
        'network-request-failed' || 'unavailable' => AuthFailureCode.network,
        _ => AuthFailureCode.unknown,
      };
}

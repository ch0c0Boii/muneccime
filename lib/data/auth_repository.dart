import '../domain/user_profile.dart';

/// Why an auth action failed. Screens turn these into translated messages.
enum AuthFailureCode {
  wrongCredentials,
  emailInUse,
  weakPassword,
  network,
  invalidBirthDate,

  /// Anything Firebase reports that we don't handle separately.
  unknown,
}

class AuthFailure implements Exception {
  const AuthFailure(this.code);

  final AuthFailureCode code;

  @override
  String toString() => 'AuthFailure(${code.name})';
}

/// Everything the app needs from "accounts". Screens only know this
/// interface, never Firebase itself.
abstract class AuthRepository {
  /// The signed-in user's uid, or null when signed out.
  Stream<String?> authState();

  /// Creates the account and its `users/{uid}` profile.
  /// Throws [AuthFailure]. An invalid birth date is rejected before
  /// any account is created.
  Future<void> signUp({
    required String fullName,
    required String email,
    required String password,
    required DateTime birthDate,
  });

  Future<void> signIn({required String email, required String password});

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();

  /// The signed-in user's profile, or null when signed out.
  Stream<UserProfile?> profile();

  /// Deletes everything of the signed-in user, in this order:
  /// password check, readings, `users/{uid}`, then the account itself.
  /// A wrong password throws [AuthFailure] and deletes nothing.
  Future<void> deleteAccount({required String password});
}

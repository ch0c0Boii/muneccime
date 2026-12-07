import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/auth_repository.dart';
import '../../data/firebase_auth_repository.dart';
import '../../domain/user_profile.dart';
import '../../l10n/app_localizations.dart';
import '../tarot/tarot_providers.dart';

/// The one AuthRepository the app uses. Tests override it with a fake.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(
    auth: FirebaseAuth.instance,
    firestore: FirebaseFirestore.instance,
    readings: ref.watch(readingsRepositoryProvider),
  ),
);

/// Signed-in uid, or null. The app's first screen depends on this.
final authStateProvider = StreamProvider<String?>(
  (ref) => ref.watch(authRepositoryProvider).authState(),
);

/// Signed-in user's profile, or null.
final profileProvider = StreamProvider<UserProfile?>(
  (ref) => ref.watch(authRepositoryProvider).profile(),
);

/// Shared by login and sign-up: an [AuthFailureCode] as a translated text.
String authFailureMessage(AppLocalizations l, AuthFailureCode code) =>
    switch (code) {
      AuthFailureCode.wrongCredentials => l.authErrorWrongCredentials,
      AuthFailureCode.emailInUse => l.authErrorEmailInUse,
      AuthFailureCode.weakPassword => l.authErrorWeakPassword,
      AuthFailureCode.network => l.authErrorNetwork,
      AuthFailureCode.invalidBirthDate => l.authErrorInvalidBirthDate,
      AuthFailureCode.unknown => l.authErrorUnknown,
    };

/// Simple shape check (something@something.something). Firebase does the
/// real check; this only catches typos early.
bool looksLikeEmail(String value) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());

/// Minimum password length (Firebase also requires 6).
const minPasswordLength = 6;

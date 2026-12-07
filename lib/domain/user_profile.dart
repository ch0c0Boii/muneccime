import 'zodiac.dart';

/// A signed-up user, as stored in Firestore at `users/{uid}`.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.birthDate,
  });

  final String uid;
  final String fullName;
  final String email;
  final DateTime birthDate;

  /// Never stored: always calculated from the birth date.
  ZodiacSign get sign => findZodiac(birthDate);
}

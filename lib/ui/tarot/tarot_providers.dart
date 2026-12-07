import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/firestore_readings_repository.dart';
import '../../data/firestore_tarot_usage_repository.dart';
import '../../data/readings_repository.dart';
import '../../data/tarot_usage_repository.dart';
import '../../domain/saved_reading.dart';
import '../../domain/tarot_card.dart';
import '../../domain/tarot_draw.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_providers.dart';
import '../content_providers.dart';

/// Where readings are saved. Tests override it with a fake.
final readingsRepositoryProvider = Provider<ReadingsRepository>(
  (ref) => FirestoreReadingsRepository(FirebaseFirestore.instance),
);

/// Daily reading counter. Tests override it with a fake.
final tarotUsageRepositoryProvider = Provider<TarotUsageRepository>(
  (ref) => FirestoreTarotUsageRepository(FirebaseFirestore.instance),
);

/// Readings the signed-in user has drawn today. Starts over at midnight,
/// because [todayProvider] changes then.
final tarotUsedTodayProvider = StreamProvider<int>((ref) {
  final uid = ref.watch(authStateProvider).value;
  if (uid == null) return Stream.value(0);
  return ref
      .watch(tarotUsageRepositoryProvider)
      .watchUsed(uid, day: dayKey(ref.watch(todayProvider)));
});

/// Random source for drawing cards. Tests use a seeded one.
final randomProvider = Provider<Random>((ref) => Random());

/// The 22 cards in the app language, sorted by id so that
/// `deck[cardId]` is always the right card (ids are 0-21, checked by
/// content_assets_test), whatever the order in the JSON file.
final tarotDeckProvider = FutureProvider<List<TarotCard>>((ref) async {
  final deck = await ref
      .watch(contentRepositoryProvider)
      .tarotDeck(lang: ref.watch(appLanguageProvider));
  return [...deck]..sort((a, b) => a.id.compareTo(b.id));
});

/// The signed-in user's saved readings, newest first.
final savedReadingsProvider = StreamProvider<List<SavedReading>>((ref) {
  final uid = ref.watch(authStateProvider).value;
  if (uid == null) return Stream.value(const []);
  return ref.watch(readingsRepositoryProvider).watch(uid);
});

/// 'past' -> "Past" / "Geçmiş". Null for one-card readings.
String? positionLabel(AppLocalizations l, String? position) =>
    switch (position) {
      'past' => l.positionPast,
      'present' => l.positionPresent,
      'future' => l.positionFuture,
      _ => null,
    };

/// A Firestore-style random id (20 letters/digits), made on the phone.
String newReadingId() {
  const chars =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
  final random = Random.secure();
  return String.fromCharCodes(
    List.generate(20, (_) => chars.codeUnitAt(random.nextInt(chars.length))),
  );
}

/// Picture of card [id]: the original 1909 Rider-Waite-Smith deck
/// (Pamela Colman Smith, public domain; scans from Wikimedia Commons).
String tarotImagePath(int id) =>
    'assets/images/tarot/${id.toString().padLeft(2, '0')}.jpg';

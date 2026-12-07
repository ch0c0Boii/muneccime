import '../domain/tarot_card.dart';
import '../domain/zodiac.dart';

/// Where horoscope texts and tarot cards come from.
///
/// The app only talks to this interface. Today the content is bundled in
/// the app ([AssetContentRepository]); later a Firestore or external-API
/// version can be added without touching the screens.
abstract class ContentRepository {
  /// Today's text for [sign] on the local calendar day of [date].
  /// [lang] is `'tr'` or `'en'`.
  Future<String> dailyHoroscope({
    required ZodiacSign sign,
    required DateTime date,
    required String lang,
  });

  /// All 22 major arcana cards in [lang].
  Future<List<TarotCard>> tarotDeck({required String lang});
}

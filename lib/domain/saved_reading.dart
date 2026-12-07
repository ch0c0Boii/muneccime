import 'tarot_draw.dart';

/// A tarot reading the user saved. Only card ids and positions are kept;
/// names and meanings come from the deck in the current language.
class SavedReading {
  const SavedReading({
    required this.id,
    required this.createdAt,
    required this.cards,
  });

  final String id;
  final DateTime createdAt;
  final List<DrawnCard> cards;
}

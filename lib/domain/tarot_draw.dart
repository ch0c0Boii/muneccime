import 'dart:math';

/// Number of cards in the deck (major arcana, ids 0-21).
const deckSize = 22;

/// Positions of a three-card reading, in order.
const threeCardPositions = ['past', 'present', 'future'];

/// Draws [count] different card ids (0-21). [count] must be 1 or 3.
/// [random] is passed in so tests can use a seeded one.
List<int> drawCards({required int count, required Random random}) {
  if (count != 1 && count != 3) {
    throw ArgumentError.value(count, 'count', 'must be 1 or 3');
  }
  // Shuffle the whole deck and take the top cards: like a real deck,
  // a card can't come up twice.
  final deck = List<int>.generate(deckSize, (i) => i)..shuffle(random);
  return deck.take(count).toList();
}

/// One card in a reading. [position] is past/present/future, or null in a
/// one-card reading.
class DrawnCard {
  const DrawnCard({required this.cardId, this.position});

  final int cardId;
  final String? position;

  @override
  bool operator ==(Object other) =>
      other is DrawnCard &&
      other.cardId == cardId &&
      other.position == position;

  @override
  int get hashCode => Object.hash(cardId, position);

  @override
  String toString() => 'DrawnCard($cardId, $position)';
}

/// How many tarot readings (one card or three, each counts as one)
/// a user may draw per calendar day.
const dailyTarotLimit = 3;

/// The local calendar day of [time] as 'yyyy-mm-dd', used to count
/// readings per day.
String dayKey(DateTime time) =>
    '${time.year.toString().padLeft(4, '0')}-'
    '${time.month.toString().padLeft(2, '0')}-'
    '${time.day.toString().padLeft(2, '0')}';

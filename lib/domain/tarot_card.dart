/// One of the 22 major arcana cards, in one language.
class TarotCard {
  const TarotCard({
    required this.id,
    required this.name,
    required this.meaning,
    required this.past,
    required this.present,
    required this.future,
  });

  /// Builds a card from one item of `tarot.json`.
  factory TarotCard.fromJson(Map<String, dynamic> json) => TarotCard(
    id: json['id'] as int,
    name: json['name'] as String,
    meaning: json['meaning'] as String,
    past: json['past'] as String,
    present: json['present'] as String,
    future: json['future'] as String,
  );

  /// 0-21. Same id in every language, so saved readings store only the id.
  final int id;
  final String name;

  /// General meaning, shown in a one-card reading.
  final String meaning;

  /// The card read in that position of a three-card reading.
  final String past;
  final String present;
  final String future;

  /// The text to show for [position] ('past', 'present', 'future'),
  /// or the general meaning when there is no position.
  String textFor(String? position) => switch (position) {
    'past' => past,
    'present' => present,
    'future' => future,
    _ => meaning,
  };
}

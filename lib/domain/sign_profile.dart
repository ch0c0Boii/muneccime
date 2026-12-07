/// Fixed facts and a short portrait of one sign, from signs.json.
class SignProfile {
  const SignProfile({
    required this.planet,
    required this.about,
    required this.strengths,
    required this.weaknesses,
    required this.luckyColor,
    required this.luckyNumber,
    required this.luckyStone,
  });

  factory SignProfile.fromJson(Map<String, dynamic> json) => SignProfile(
    planet: json['planet'] as String,
    about: json['about'] as String,
    strengths: (json['strengths'] as List).cast<String>(),
    weaknesses: (json['weaknesses'] as List).cast<String>(),
    luckyColor: json['luckyColor'] as String,
    luckyNumber: json['luckyNumber'] as int,
    luckyStone: json['luckyStone'] as String,
  );

  final String planet;
  final String about;
  final List<String> strengths;
  final List<String> weaknesses;
  final String luckyColor;
  final int luckyNumber;
  final String luckyStone;
}

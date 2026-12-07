import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/daily_index.dart';
import '../domain/tarot_card.dart';
import '../domain/zodiac.dart';
import 'content_repository.dart';

/// Reads content from the JSON files bundled in `assets/content/<lang>/`.
///
/// Each file is read and parsed once, then kept in memory.
class AssetContentRepository implements ContentRepository {
  AssetContentRepository(this._bundle);

  static const supportedLanguages = {'tr', 'en'};
  static const fallbackLanguage = 'en';

  final AssetBundle _bundle;

  // Cache: language -> parsed file. We store the Future (not the result), so
  // two calls made at the same time still read the file only once.
  final _horoscopes = <String, Future<Map<String, List<String>>>>{};
  final _decks = <String, Future<List<TarotCard>>>{};

  @override
  Future<String> dailyHoroscope({
    required ZodiacSign sign,
    required DateTime date,
    required String lang,
  }) async {
    final pools = await _horoscopes.putIfAbsent(
      _lang(lang),
      () => _loadHoroscopes(_lang(lang)),
    );
    final pool = pools[sign.name];
    if (pool == null || pool.isEmpty) {
      throw StateError('No horoscope texts for ${sign.name} ($lang)');
    }
    return pool[dailyIndex(sign: sign, date: date, poolSize: pool.length)];
  }

  @override
  Future<List<TarotCard>> tarotDeck({required String lang}) {
    return _decks.putIfAbsent(_lang(lang), () => _loadDeck(_lang(lang)));
  }

  String _lang(String lang) =>
      supportedLanguages.contains(lang) ? lang : fallbackLanguage;

  Future<Map<String, List<String>>> _loadHoroscopes(String lang) async {
    final raw = await _bundle.loadString(
      'assets/content/$lang/horoscopes.json',
    );
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return {
      for (final entry in json.entries)
        entry.key: (entry.value as List).cast<String>(),
    };
  }

  Future<List<TarotCard>> _loadDeck(String lang) async {
    final raw = await _bundle.loadString('assets/content/$lang/tarot.json');
    final json = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    return List.unmodifiable(json.map(TarotCard.fromJson));
  }
}

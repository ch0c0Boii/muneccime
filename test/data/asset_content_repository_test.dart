import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:horoscopeagalar/data/asset_content_repository.dart';
import 'package:horoscopeagalar/domain/zodiac.dart';

/// An in-memory AssetBundle: returns the given file contents and counts
/// how many times each file was read.
class FakeBundle extends CachingAssetBundle {
  FakeBundle(this.files);

  final Map<String, String> files;
  final Map<String, int> loads = {};

  @override
  Future<ByteData> load(String key) async {
    final content = files[key];
    if (content == null) throw StateError('Asset not found: $key');
    loads[key] = (loads[key] ?? 0) + 1;
    return ByteData.sublistView(utf8.encode(content));
  }

  // CachingAssetBundle caches strings itself; turn that off so the
  // test sees whether *our* repository caches.
  @override
  Future<String> loadString(String key, {bool cache = true}) =>
      super.loadString(key, cache: false);
}

String _horoscopes(String lang) => jsonEncode({
  for (final sign in ZodiacSign.values)
    sign.name: [for (var i = 0; i < 30; i++) '$lang ${sign.name} $i'],
});

String _tarot(String lang) => jsonEncode([
  for (var id = 0; id < 22; id++)
    {
      'id': id,
      'name': '$lang card $id',
      'meaning': '$lang meaning $id',
      'past': '$lang past $id',
      'present': '$lang present $id',
      'future': '$lang future $id',
    },
]);

void main() {
  late FakeBundle bundle;
  late AssetContentRepository repo;

  setUp(() {
    bundle = FakeBundle({
      for (final lang in ['tr', 'en']) ...{
        'assets/content/$lang/horoscopes.json': _horoscopes(lang),
        'assets/content/$lang/tarot.json': _tarot(lang),
      },
    });
    repo = AssetContentRepository(bundle);
  });

  group('dailyHoroscope', () {
    test('same sign and day give the same text', () async {
      final a = await repo.dailyHoroscope(
        sign: ZodiacSign.leo,
        date: DateTime(2026, 5, 1, 8),
        lang: 'en',
      );
      final b = await repo.dailyHoroscope(
        sign: ZodiacSign.leo,
        date: DateTime(2026, 5, 1, 22),
        lang: 'en',
      );
      expect(a, b);
    });

    test('consecutive days give different texts', () async {
      final a = await repo.dailyHoroscope(
        sign: ZodiacSign.leo,
        date: DateTime(2026, 5, 1),
        lang: 'en',
      );
      final b = await repo.dailyHoroscope(
        sign: ZodiacSign.leo,
        date: DateTime(2026, 5, 2),
        lang: 'en',
      );
      expect(a, isNot(b));
    });

    test('uses the requested language and sign', () async {
      final text = await repo.dailyHoroscope(
        sign: ZodiacSign.aries,
        date: DateTime(2026, 1, 1),
        lang: 'tr',
      );
      expect(text, 'tr aries 0');
    });

    test('unsupported language falls back to English', () async {
      final text = await repo.dailyHoroscope(
        sign: ZodiacSign.aries,
        date: DateTime(2026, 1, 1),
        lang: 'de',
      );
      expect(text, 'en aries 0');
    });

    test('reads each JSON file only once (cache)', () async {
      for (var d = 1; d <= 5; d++) {
        await repo.dailyHoroscope(
          sign: ZodiacSign.leo,
          date: DateTime(2026, 5, d),
          lang: 'en',
        );
      }
      expect(bundle.loads['assets/content/en/horoscopes.json'], 1);
    });
  });

  group('tarotDeck', () {
    test('returns 22 cards in the requested language', () async {
      final deck = await repo.tarotDeck(lang: 'tr');
      expect(deck, hasLength(22));
      expect(deck.first.name, 'tr card 0');
      expect(deck.map((c) => c.id).toSet(), hasLength(22));
    });

    test('reads the tarot file only once (cache)', () async {
      await repo.tarotDeck(lang: 'en');
      await repo.tarotDeck(lang: 'en');
      expect(bundle.loads['assets/content/en/tarot.json'], 1);
    });
  });
}

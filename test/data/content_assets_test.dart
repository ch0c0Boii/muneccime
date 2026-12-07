// Checks the REAL content files in assets/content/.
// Keep this test unchanged when the placeholder texts are replaced (Task 9).
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:horoscopeagalar/domain/compatibility.dart';
import 'package:horoscopeagalar/domain/moon_phase.dart';
import 'package:horoscopeagalar/domain/zodiac.dart';
import 'package:horoscopeagalar/ui/tarot/tarot_providers.dart';

const languages = ['tr', 'en'];
const textsPerSign = 30;
const tarotCardCount = 22;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every tarot card has a picture', () async {
    for (var id = 0; id < tarotCardCount; id++) {
      final bytes = await rootBundle.load(tarotImagePath(id));
      expect(bytes.lengthInBytes, greaterThan(0), reason: 'card $id');
    }
  });

  for (final lang in languages) {
    group('$lang content', () {
      test(
        'horoscopes.json: every sign has exactly 30 non-empty texts',
        () async {
          final raw = await rootBundle.loadString(
            'assets/content/$lang/horoscopes.json',
          );
          final json = jsonDecode(raw) as Map<String, dynamic>;

          expect(
            json.keys.toSet(),
            ZodiacSign.values.map((s) => s.name).toSet(),
            reason: 'keys must be exactly the 12 sign names',
          );

          for (final sign in ZodiacSign.values) {
            final texts = (json[sign.name] as List).cast<String>();
            expect(texts, hasLength(textsPerSign), reason: sign.name);
            for (final (i, text) in texts.indexed) {
              expect(text.trim(), isNotEmpty, reason: '${sign.name} #$i');
            }
            expect(
              texts.toSet(),
              hasLength(textsPerSign),
              reason: '${sign.name} has duplicate texts',
            );
          }
        },
      );

      test('tarot.json: 22 cards, ids 0-21, every text filled', () async {
        final raw = await rootBundle.loadString(
          'assets/content/$lang/tarot.json',
        );
        final cards = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();

        expect(cards, hasLength(tarotCardCount));
        expect(cards.map((c) => c['id']).toSet(), {
          for (var i = 0; i < tarotCardCount; i++) i,
        });
        for (final card in cards) {
          expect(
            (card['name'] as String).trim(),
            isNotEmpty,
            reason: 'card ${card['id']} name',
          );
          // meaning = one-card reading; past/present/future = the card
          // in that position of a three-card reading.
          for (final field in ['meaning', 'past', 'present', 'future']) {
            expect(
              card[field],
              isA<String>(),
              reason: 'card ${card['id']} $field missing',
            );
            expect(
              (card[field] as String).trim(),
              isNotEmpty,
              reason: 'card ${card['id']} $field empty',
            );
          }
        }
      });
    });
  }

  for (final lang in languages) {
    group('$lang extras', () {
      Future<Map<String, dynamic>> load(String name) async =>
          jsonDecode(await rootBundle
                  .loadString('assets/content/$lang/$name.json'))
              as Map<String, dynamic>;

      test('signs.json: a full profile for each of the 12 signs', () async {
        final json = await load('signs');
        expect(json.keys.toSet(), ZodiacSign.values.map((s) => s.name).toSet());
        for (final MapEntry(:key, :value) in json.entries) {
          final p = value as Map<String, dynamic>;
          for (final field in ['planet', 'about', 'luckyColor', 'luckyStone']) {
            expect((p[field] as String).trim(), isNotEmpty, reason: '$key $field');
          }
          expect(p['luckyNumber'], isA<int>(), reason: key);
          expect((p['strengths'] as List), hasLength(3), reason: key);
          expect((p['weaknesses'] as List), hasLength(3), reason: key);
        }
      });

      test('compatibility.json: one text for each of the 10 element pairs',
          () async {
        final json = await load('compatibility');
        final pairs = {
          for (final a in ZodiacSign.values)
            for (final b in ZodiacSign.values) elementPairKey(a, b),
        };
        expect(json.keys.toSet(), pairs);
        for (final text in json.values) {
          expect((text as String).trim(), isNotEmpty);
        }
      });

      test('pairs.json: a text for every opposite and every same-sign pair',
          () async {
        final json = await load('pairs');
        final expected = {
          for (final sign in ZodiacSign.values) ...{
            signPairKey(sign, sign),
            signPairKey(sign, oppositeSign(sign)),
          },
        };
        expect(expected, hasLength(18));
        expect(json.keys.toSet(), expected);
        for (final text in json.values) {
          expect((text as String).trim(), isNotEmpty);
        }
      });

      test('moon.json: a name and a text for each of the 8 phases', () async {
        final json = await load('moon');
        expect(json.keys.toSet(), MoonPhase.values.map((p) => p.name).toSet());
        for (final value in json.values) {
          expect((value['name'] as String).trim(), isNotEmpty);
          expect((value['text'] as String).trim(), isNotEmpty);
        }
      });
    });
  }
}

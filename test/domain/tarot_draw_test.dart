import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:horoscopeagalar/domain/tarot_draw.dart';

void main() {
  test('three cards never repeat', () {
    final random = Random(1);
    for (var i = 0; i < 1000; i++) {
      final ids = drawCards(count: 3, random: random);
      expect(ids, hasLength(3));
      expect(ids.toSet(), hasLength(3), reason: 'draw $i: $ids');
    }
  });

  test('1000 draws stay within 0-21', () {
    final random = Random(2);
    for (var i = 0; i < 1000; i++) {
      for (final count in [1, 3]) {
        for (final id in drawCards(count: count, random: random)) {
          expect(id, inInclusiveRange(0, deckSize - 1));
        }
      }
    }
  });

  test('one card draws exactly one', () {
    expect(drawCards(count: 1, random: Random(3)), hasLength(1));
  });

  test('every card can come up', () {
    final random = Random(4);
    final seen = <int>{};
    for (var i = 0; i < 1000; i++) {
      seen.addAll(drawCards(count: 3, random: random));
    }
    expect(seen, hasLength(deckSize));
  });

  test('count other than 1 or 3 throws ArgumentError', () {
    for (final count in [0, 2, 4, -1, 22]) {
      expect(
        () => drawCards(count: count, random: Random()),
        throwsArgumentError,
        reason: 'count $count',
      );
    }
  });

  test('the same seed gives the same draw', () {
    expect(
      drawCards(count: 3, random: Random(42)),
      drawCards(count: 3, random: Random(42)),
    );
  });
}

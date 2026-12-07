import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:horoscopeagalar/app.dart';
import 'package:horoscopeagalar/data/content_repository.dart';
import 'package:horoscopeagalar/data/readings_repository.dart';
import 'package:horoscopeagalar/data/tarot_usage_repository.dart';
import 'package:horoscopeagalar/domain/saved_reading.dart';
import 'package:horoscopeagalar/domain/tarot_card.dart';
import 'package:horoscopeagalar/domain/tarot_draw.dart';
import 'package:horoscopeagalar/domain/zodiac.dart';
import 'package:horoscopeagalar/ui/auth/auth_providers.dart';
import 'package:horoscopeagalar/ui/content_providers.dart';
import 'package:horoscopeagalar/ui/locale_provider.dart';
import 'package:horoscopeagalar/ui/tarot/tarot_providers.dart';
import 'package:horoscopeagalar/ui/tarot/tarot_screen.dart';

class FakeContent implements ContentRepository {
  @override
  Future<String> dailyHoroscope({
    required ZodiacSign sign,
    required DateTime date,
    required String lang,
  }) async => '';

  @override
  Future<List<TarotCard>> tarotDeck({required String lang}) async => [
    for (var i = 0; i < deckSize; i++)
      TarotCard(
        id: i,
        name: 'Card $i',
        meaning: 'Meaning $i',
        past: 'Past text $i',
        present: 'Present text $i',
        future: 'Future text $i',
      ),
  ];
}

class FakeReadings implements ReadingsRepository {
  final saved = <SavedReading>[];
  int saveCalls = 0;

  /// When set, save() waits until it is completed (a slow network).
  Completer<void>? gate;

  /// When set, save() throws it (a network error).
  Object? error;

  @override
  Future<void> save(String uid, SavedReading r) async {
    saveCalls++;
    if (gate != null) await gate!.future;
    if (error != null) throw error!;
    saved.add(r);
  }

  @override
  Stream<List<SavedReading>> watch(String uid) => Stream.value(saved);

  @override
  Future<void> delete(String uid, String id) async {}

  @override
  Future<void> deleteAll(String uid) async {}
}

/// In-memory daily counter.
class FakeUsage implements TarotUsageRepository {
  int used = 0;

  /// When set, use() throws it (a network error).
  Object? error;

  final _changes = StreamController<int>.broadcast();

  @override
  Stream<int> watchUsed(String uid, {required String day}) async* {
    yield used;
    yield* _changes.stream;
  }

  @override
  Future<int> use(String uid, {required String day, required int limit}) async {
    if (error != null) throw error!;
    if (used >= limit) throw const DailyLimitReached();
    _changes.add(++used);
    return used;
  }
}

const drawButton = Key('tarot-draw');
const saveButton = Key('tarot-save');
const oneCardChoice = Key('tarot-count-1');

void main() {
  late FakeReadings readings;
  late FakeUsage usage;

  Future<void> pump(WidgetTester tester, {int usedToday = 0}) async {
    // Tall screen so all three cards are built at once.
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    readings = FakeReadings();
    usage = FakeUsage()..used = usedToday;
    final container = ProviderContainer(
      overrides: [
        contentRepositoryProvider.overrideWithValue(FakeContent()),
        readingsRepositoryProvider.overrideWithValue(readings),
        tarotUsageRepositoryProvider.overrideWithValue(usage),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 4, 21, 30)),
        randomProvider.overrideWithValue(Random(7)),
        authStateProvider.overrideWith((ref) => Stream.value('u1')),
      ],
    );
    container.read(localeProvider.notifier).setLocale(const Locale('en'));
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const HoroscopeApp(home: TarotScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Draws, then turns every card face up.
  Future<void> draw(WidgetTester tester) async {
    await tester.tap(find.byKey(drawButton));
    await tester.pumpAndSettle();
    for (
      var i = 0;
      find.byKey(Key('tarot-card-$i')).evaluate().isNotEmpty;
      i++
    ) {
      await tester.tap(find.byKey(Key('tarot-card-$i')));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('drawing first shuffles the deck, then deals the cards', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byKey(drawButton));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byKey(const Key('tarot-shuffle')), findsOneWidget);
    expect(find.byKey(const Key('tarot-card-0')), findsNothing);
    // No second draw while shuffling.
    expect(
      tester.widget<FilledButton>(find.byKey(drawButton)).onPressed,
      isNull,
    );

    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tarot-shuffle')), findsNothing);
    expect(find.byKey(const Key('tarot-card-0')), findsOneWidget);
  });

  testWidgets('cards land face down and turn over one by one when tapped', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byKey(drawButton));
    await tester.pumpAndSettle();

    final [past, present, _] = drawCards(count: 3, random: Random(7));
    // Face down: positions are shown, names and texts are hidden.
    expect(find.text('Past'), findsOneWidget);
    expect(find.text('Card $past'), findsNothing);
    expect(find.text('Tap to turn over'), findsNWidgets(3));
    expect(find.byKey(saveButton), findsNothing);

    await tester.tap(find.byKey(const Key('tarot-card-0')));
    await tester.pumpAndSettle();
    expect(find.text('Card $past'), findsOneWidget);
    expect(find.text('Past text $past'), findsOneWidget);
    expect(find.text('Card $present'), findsNothing);
    expect(find.byKey(saveButton), findsNothing);

    // Save appears once every card is open.
    await tester.tap(find.byKey(const Key('tarot-card-1')));
    await tester.tap(find.byKey(const Key('tarot-card-2')));
    await tester.pumpAndSettle();
    expect(find.byKey(saveButton), findsOneWidget);
  });

  testWidgets('drawing shows three cards with their position texts', (
    tester,
  ) async {
    await pump(tester);
    await draw(tester);

    // Each card shows the text for its own position, not the general one.
    final [past, present, future] = drawCards(count: 3, random: Random(7));
    for (final id in [past, present, future]) {
      expect(find.text('Card $id'), findsOneWidget);
    }
    expect(find.text('Past text $past'), findsOneWidget);
    expect(find.text('Present text $present'), findsOneWidget);
    expect(find.text('Future text $future'), findsOneWidget);
    expect(find.textContaining('Meaning '), findsNothing);
    expect(find.text('Past'), findsOneWidget);
    expect(find.text('Present'), findsOneWidget);
    expect(find.text('Future'), findsOneWidget);
  });

  testWidgets('each drawn card shows its own picture', (tester) async {
    await pump(tester);
    await draw(tester);

    final ids = drawCards(count: 3, random: Random(7));
    final shown = tester
        .widgetList<Image>(find.byType(Image))
        .map((i) => (i.image as AssetImage).assetName)
        .toList();
    expect(shown, [for (final id in ids) tarotImagePath(id)]);
  });

  testWidgets('one-card mode shows a single card without a position', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byKey(oneCardChoice));
    await tester.pumpAndSettle();
    await draw(tester);

    // One card: the general meaning, no position.
    expect(find.textContaining('Meaning '), findsOneWidget);
    expect(find.text('Past'), findsNothing);
    expect(find.textContaining('Past text'), findsNothing);
  });

  testWidgets('a fast double tap on Save makes only one record', (
    tester,
  ) async {
    await pump(tester);
    await draw(tester);

    readings.gate = Completer<void>();
    await tester.tap(find.byKey(saveButton));
    await tester.pump();
    await tester.tap(find.byKey(saveButton), warnIfMissed: false);
    await tester.pump();

    readings.gate!.complete();
    await tester.pumpAndSettle();

    expect(readings.saveCalls, 1);
    expect(readings.saved, hasLength(1));
    expect(readings.saved.single.cards, hasLength(3));
  });

  testWidgets('a network error shows a message and does not crash', (
    tester,
  ) async {
    await pump(tester);
    await draw(tester);

    readings.error = FirebaseException(
      plugin: 'cloud_firestore',
      code: 'unavailable',
    );
    await tester.tap(find.byKey(saveButton));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Could not save. Please try again.'), findsOneWidget);
    expect(readings.saved, isEmpty);

    // The user can try again.
    readings.error = null;
    await tester.tap(find.byKey(saveButton));
    await tester.pumpAndSettle();
    expect(readings.saved, hasLength(1));
  });

  testWidgets('shows how many readings are left today', (tester) async {
    await pump(tester);
    expect(find.text('Readings left today: 3 of 3'), findsOneWidget);

    await draw(tester);
    expect(usage.used, 1);
    expect(find.text('Readings left today: 2 of 3'), findsOneWidget);
  });

  testWidgets('when today\'s readings are used up, drawing is closed until '
      'midnight', (tester) async {
    await pump(tester, usedToday: 3);

    expect(
      tester.widget<FilledButton>(find.byKey(drawButton)).onPressed,
      isNull,
    );
    expect(
      find.text(
        'The cards have spoken enough for today. '
        'We will be waiting for you tomorrow.',
      ),
      findsOneWidget,
    );
    // The fake clock says 21:30, so midnight is 2 h 30 min away.
    expect(find.text('New readings in 2 h 30 min'), findsOneWidget);
  });

  testWidgets('if the count cannot be checked, nothing is drawn', (
    tester,
  ) async {
    await pump(tester);
    usage.error = FirebaseException(
      plugin: 'cloud_firestore',
      code: 'unavailable',
    );

    await tester.tap(find.byKey(drawButton));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('tarot-shuffle')), findsNothing);
    expect(find.byKey(const Key('tarot-card-0')), findsNothing);
    expect(
      find.text(
        'Could not check your readings. '
        'Please check your connection and try again.',
      ),
      findsOneWidget,
    );
  });
}

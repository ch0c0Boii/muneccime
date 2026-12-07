import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:horoscopeagalar/app.dart';
import 'package:horoscopeagalar/data/content_repository.dart';
import 'package:horoscopeagalar/domain/tarot_card.dart';
import 'package:horoscopeagalar/domain/zodiac.dart';
import 'package:horoscopeagalar/ui/content_providers.dart';
import 'package:horoscopeagalar/ui/locale_provider.dart';
import 'package:horoscopeagalar/ui/zodiac/horoscope_screen.dart';
import 'package:horoscopeagalar/ui/zodiac/zodiac_badge.dart';
import 'package:horoscopeagalar/ui/zodiac/zodiac_list_screen.dart';

/// Returns a text that tells us exactly what was asked for.
class FakeContent implements ContentRepository {
  @override
  Future<String> dailyHoroscope({
    required ZodiacSign sign,
    required DateTime date,
    required String lang,
  }) async => '$lang:${sign.name}:${date.year}-${date.month}-${date.day}';

  @override
  Future<List<TarotCard>> tarotDeck({required String lang}) async => [];
}

void main() {
  // The fake clock. Tests change it to move time forward.
  late DateTime now;

  Future<ProviderContainer> pump(
    WidgetTester tester,
    Widget home, {
    Locale locale = const Locale('en'),
  }) async {
    final container = ProviderContainer(
      overrides: [
        contentRepositoryProvider.overrideWithValue(FakeContent()),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    container.read(localeProvider.notifier).setLocale(locale);
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: HoroscopeApp(home: home),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('shows today\'s text for the sign and the disclaimer', (
    tester,
  ) async {
    now = DateTime(2026, 3, 10, 14, 0);
    await pump(tester, const HoroscopeScreen(ZodiacSign.leo));

    expect(find.text('en:leo:2026-3-10'), findsOneWidget);
    expect(find.text('For entertainment purposes only.'), findsOneWidget);
  });

  testWidgets('text moves to the next day at midnight while the app is open', (
    tester,
  ) async {
    now = DateTime(2026, 3, 10, 23, 59, 50);
    await pump(tester, const HoroscopeScreen(ZodiacSign.leo));
    expect(find.text('en:leo:2026-3-10'), findsOneWidget);

    // 15 seconds later it is the next day.
    now = DateTime(2026, 3, 11, 0, 0, 5);
    await tester.pump(const Duration(seconds: 15));
    await tester.pumpAndSettle();

    expect(find.text('en:leo:2026-3-11'), findsOneWidget);
  });

  testWidgets('changing the language changes the text language', (
    tester,
  ) async {
    now = DateTime(2026, 3, 10, 14, 0);
    final container = await pump(tester, const HoroscopeScreen(ZodiacSign.leo));
    expect(find.text('en:leo:2026-3-10'), findsOneWidget);

    container.read(localeProvider.notifier).setLocale(const Locale('tr'));
    await tester.pumpAndSettle();

    expect(find.text('tr:leo:2026-3-10'), findsOneWidget);
    expect(find.text('Eğlence amaçlıdır.'), findsOneWidget);
  });

  testWidgets('the list shows 12 signs and tapping one opens its horoscope', (
    tester,
  ) async {
    // A tall test screen, so all 12 rows are built at once.
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    now = DateTime(2026, 3, 10, 14, 0);
    await pump(tester, const ZodiacListScreen());

    expect(find.byType(ZodiacBadge), findsNWidgets(12));

    await tester.tap(find.text('Scorpio'));
    await tester.pumpAndSettle();

    expect(find.byType(HoroscopeScreen), findsOneWidget);
    expect(find.text('en:scorpio:2026-3-10'), findsOneWidget);
  });
}

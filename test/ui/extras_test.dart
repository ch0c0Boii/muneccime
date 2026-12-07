import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:horoscopeagalar/app.dart';
import 'package:horoscopeagalar/data/content_repository.dart';
import 'package:horoscopeagalar/domain/compatibility.dart';
import 'package:horoscopeagalar/domain/tarot_card.dart';
import 'package:horoscopeagalar/domain/user_profile.dart';
import 'package:horoscopeagalar/domain/zodiac.dart';
import 'package:horoscopeagalar/ui/auth/auth_providers.dart';
import 'package:horoscopeagalar/ui/coffee/coffee_screen.dart';
import 'package:horoscopeagalar/ui/compatibility/compatibility_screen.dart';
import 'package:horoscopeagalar/ui/content_providers.dart';
import 'package:horoscopeagalar/ui/extras_providers.dart';
import 'package:horoscopeagalar/ui/locale_provider.dart';
import 'package:horoscopeagalar/ui/profile/profile_screen.dart';
import 'package:horoscopeagalar/ui/zodiac/horoscope_screen.dart';

// Horoscope texts are faked; the extras (signs, compatibility, moon)
// come from the real files in assets/content/.
class FakeContent implements ContentRepository {
  @override
  Future<String> dailyHoroscope({
    required ZodiacSign sign,
    required DateTime date,
    required String lang,
  }) async => 'text:${sign.name}';

  @override
  Future<List<TarotCard>> tarotDeck({required String lang}) async => [];
}

final scorpioUser = UserProfile(
  uid: 'u1',
  fullName: 'Deniz',
  email: 'deniz@example.com',
  birthDate: DateTime(1995, 11, 5),
);

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    DateTime? now,
    Size size = const Size(800, 2400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [
        contentRepositoryProvider.overrideWithValue(FakeContent()),
        profileProvider.overrideWith((ref) => Stream.value(scorpioUser)),
        // 23 April 2024 was a full moon.
        clockProvider.overrideWithValue(() => now ?? DateTime(2024, 4, 23, 20)),
      ],
    );
    container.read(localeProvider.notifier).setLocale(const Locale('en'));
    addTearDown(container.dispose);
    // The extras are read from real files. Widget tests run on fake time,
    // so read them once in real time BEFORE building; the screens then
    // find them ready.
    await tester.runAsync(
      () => Future.wait([
        container.read(signProfilesProvider.future),
        container.read(compatibilityTextsProvider.future),
        container.read(moonTextsProvider.future),
        container.read(specialPairTextsProvider.future),
      ]),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: HoroscopeApp(home: home),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('home shows today\'s moon phase with its reading', (
    tester,
  ) async {
    await pump(tester, const ProfileScreen());

    expect(find.byKey(const Key('home-moon')), findsOneWidget);
    expect(find.text('Full Moon'), findsOneWidget);
    expect(
      find.textContaining('Celebrate what has been completed'),
      findsOneWidget,
    );
  });

  testWidgets('coffee reading tile says coming soon and opens its screen', (
    tester,
  ) async {
    await pump(tester, const ProfileScreen());

    final tile = find.byKey(const Key('home-coffee'));
    await tester.ensureVisible(tile);
    expect(
      find.descendant(of: tile, matching: find.text('Coming soon')),
      findsOneWidget,
    );

    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.byType(CoffeeScreen), findsOneWidget);
    expect(find.textContaining('Take a photo of your cup'), findsOneWidget);
  });

  testWidgets('on a normal phone every feature tile shows without scrolling', (
    tester,
  ) async {
    // A common Android phone size, in logical pixels.
    const phone = Size(412, 915);
    await pump(tester, const ProfileScreen(), size: phone);

    for (final key in [
      'home-my-sign',
      'home-signs',
      'home-tarot',
      'home-compatibility',
      'home-coffee',
    ]) {
      final rect = tester.getRect(find.byKey(Key(key)));
      expect(rect.bottom, lessThanOrEqualTo(phone.height), reason: key);
    }
  });

  testWidgets('the moon card follows the date', (tester) async {
    await pump(tester, const ProfileScreen(), now: DateTime(2024, 4, 8, 20));
    expect(find.text('New Moon'), findsOneWidget);
  });

  testWidgets('compatibility: starts with my sign, pick another, see match', (
    tester,
  ) async {
    await pump(tester, const ProfileScreen());
    await tester.tap(find.byKey(const Key('home-compatibility')));
    await tester.pumpAndSettle();
    expect(find.byType(CompatibilityScreen), findsOneWidget);

    // Left is my sign (Scorpio); right is not chosen yet.
    expect(find.byKey(const Key('compat-score')), findsNothing);

    await tester.tap(find.byKey(const Key('compat-right')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('compat-pick-pisces')));
    await tester.pumpAndSettle();

    final score = compatibilityScore(ZodiacSign.scorpio, ZodiacSign.pisces);
    expect(find.text('$score%'), findsOneWidget);
    expect(find.textContaining('Two water signs'), findsOneWidget);

    // Changing the left sign changes the result.
    await tester.tap(find.byKey(const Key('compat-left')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('compat-pick-leo')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Fire and water'), findsOneWidget);
  });

  testWidgets('opposite signs get their own, more personal text', (
    tester,
  ) async {
    await pump(tester, const CompatibilityScreen());
    await tester.tap(find.byKey(const Key('compat-right')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('compat-pick-taurus')));
    await tester.pumpAndSettle();

    // Scorpio + Taurus: the pair text, not the general earth-water one.
    expect(find.textContaining('Taurus and Scorpio'), findsOneWidget);
    expect(find.textContaining('Earth and water together'), findsNothing);
  });

  testWidgets('horoscope screen shows the sign profile', (tester) async {
    await pump(tester, const HoroscopeScreen(ZodiacSign.scorpio));

    expect(find.text('text:scorpio'), findsOneWidget);
    expect(find.text('October 23 – November 21'), findsOneWidget);
    expect(find.text('Water'), findsOneWidget);
    expect(find.text('Pluto'), findsOneWidget);
    expect(find.text('Topaz'), findsOneWidget);
    expect(find.text('Sharp intuition'), findsOneWidget);
    expect(find.text('Jealous'), findsOneWidget);
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:horoscopeagalar/app.dart';
import 'package:horoscopeagalar/data/content_repository.dart';
import 'package:horoscopeagalar/domain/tarot_card.dart';
import 'package:horoscopeagalar/domain/user_profile.dart';
import 'package:horoscopeagalar/domain/zodiac.dart';
import 'package:horoscopeagalar/ui/auth/auth_providers.dart';
import 'package:horoscopeagalar/ui/auth/login_screen.dart';
import 'package:horoscopeagalar/ui/content_providers.dart';
import 'package:horoscopeagalar/ui/locale_provider.dart';
import 'package:horoscopeagalar/ui/profile/profile_screen.dart';
import 'package:horoscopeagalar/ui/theme.dart';
import 'package:horoscopeagalar/ui/widgets/app_wordmark.dart';
import 'package:horoscopeagalar/ui/widgets/starry_background.dart';
import 'package:horoscopeagalar/ui/zodiac/horoscope_screen.dart';
import 'package:horoscopeagalar/ui/zodiac/zodiac_badge.dart';
import 'package:horoscopeagalar/ui/zodiac/zodiac_list_screen.dart';
import 'package:horoscopeagalar/ui/zodiac/zodiac_names.dart';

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
  Future<void> pump(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [
        contentRepositoryProvider.overrideWithValue(FakeContent()),
        profileProvider.overrideWith((ref) => Stream.value(scorpioUser)),
      ],
    );
    container.read(localeProvider.notifier).setLocale(const Locale('en'));
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: HoroscopeApp(home: home),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('every page, also a pushed one, sits on the starry background', (
    tester,
  ) async {
    await pump(tester, const ZodiacListScreen());
    expect(
      find.ancestor(
        of: find.byType(ZodiacListScreen),
        matching: find.byType(StarryBackground),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Scorpio'));
    await tester.pumpAndSettle();
    expect(
      find.ancestor(
        of: find.byType(HoroscopeScreen),
        matching: find.byType(StarryBackground),
      ),
      findsOneWidget,
    );
  });

  testWidgets('sign symbols use the bundled symbol font, never emoji', (
    tester,
  ) async {
    await pump(tester, const ZodiacListScreen());

    expect(find.byType(ZodiacBadge), findsNWidgets(12));
    for (final sign in ZodiacSign.values) {
      // U+FE0E asks for the plain (text) look instead of the emoji look.
      expect(zodiacSymbol(sign), endsWith('︎'));
      final text = tester.widget<Text>(find.text(zodiacSymbol(sign)));
      expect(text.style?.fontFamily, zodiacSymbolFont, reason: sign.name);
    }
  });

  testWidgets('home screen tiles open my sign, the sign list and tarot', (
    tester,
  ) async {
    await pump(tester, const ProfileScreen());

    expect(find.text('Hello, Deniz'), findsOneWidget);
    expect(find.text('Scorpio'), findsOneWidget);

    await tester.tap(find.byKey(const Key('home-my-sign')));
    await tester.pumpAndSettle();
    expect(find.text('text:scorpio'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home-signs')));
    await tester.pumpAndSettle();
    expect(find.byType(ZodiacListScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-tarot')), findsOneWidget);
  });

  test('headings use the display font, small UI text stays plain', () {
    final text = buildAppTheme().textTheme;
    for (final style in [
      text.displaySmall,
      text.headlineMedium,
      text.headlineSmall,
      text.titleLarge,
      text.titleMedium,
      text.titleSmall,
    ]) {
      expect(style?.fontFamily, displayFont);
    }
    for (final style in [text.bodyMedium, text.labelLarge, text.bodySmall]) {
      expect(style?.fontFamily, isNot(displayFont));
    }
    expect(buildAppTheme().appBarTheme.titleTextStyle?.fontFamily, displayFont);
  });

  testWidgets('the app name is drawn as a wordmark in its own font', (
    tester,
  ) async {
    Future<void> expectWordmark() async {
      final mark = find.byType(AppWordmark);
      expect(mark, findsOneWidget);
      final text = tester.widget<Text>(
        find.descendant(of: mark, matching: find.text('MüneccimE')),
      );
      expect(text.style?.fontFamily, wordmarkFont);
    }

    await pump(tester, const ProfileScreen());
    await expectWordmark();

    await pump(tester, const LoginScreen());
    await expectWordmark();
  });

  testWidgets('the horoscope text is set in the display font', (tester) async {
    await pump(tester, const HoroscopeScreen(ZodiacSign.leo));
    final text = tester.widget<Text>(find.text('text:leo'));
    expect(text.style?.fontFamily, displayFont);
  });
}

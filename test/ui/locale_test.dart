import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:horoscopeagalar/app.dart';
import 'package:horoscopeagalar/l10n/app_localizations.dart';
import 'package:horoscopeagalar/ui/locale_provider.dart';

/// Shows the active language code and the translated disclaimer.
class _LocaleProbe extends StatelessWidget {
  const _LocaleProbe();

  @override
  Widget build(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    return Text(
      '$code|${AppLocalizations.of(context).entertainmentDisclaimer}',
    );
  }
}

void main() {
  group('resolveLocale', () {
    test('unsupported device language falls back to English', () {
      expect(resolveLocale(const Locale('de')), const Locale('en'));
    });

    test('Turkish device stays Turkish (region ignored)', () {
      expect(resolveLocale(const Locale('tr')), const Locale('tr'));
      expect(resolveLocale(const Locale('tr', 'TR')), const Locale('tr'));
    });

    test('unknown device language (null) falls back to English', () {
      expect(resolveLocale(null), const Locale('en'));
    });
  });

  group('HoroscopeApp locale', () {
    late ProviderContainer container;

    setUp(() => container = ProviderContainer());
    tearDown(() => container.dispose());

    Future<void> pumpApp(WidgetTester tester) => tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const HoroscopeApp(home: _LocaleProbe()),
      ),
    );

    testWidgets('German device shows English', (tester) async {
      tester.platformDispatcher.localesTestValue = const [Locale('de')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await pumpApp(tester);
      expect(find.text('en|For entertainment purposes only.'), findsOneWidget);
    });

    testWidgets('choosing tr in localeProvider switches the app to Turkish', (
      tester,
    ) async {
      tester.platformDispatcher.localesTestValue = const [Locale('en')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await pumpApp(tester);
      expect(find.textContaining('en|'), findsOneWidget);

      container.read(localeProvider.notifier).setLocale(const Locale('tr'));
      await tester.pumpAndSettle();
      expect(find.text('tr|Eğlence amaçlıdır.'), findsOneWidget);

      // Back to device language.
      container.read(localeProvider.notifier).setLocale(null);
      await tester.pumpAndSettle();
      expect(find.textContaining('en|'), findsOneWidget);
    });
  });

  group('saved language choice', () {
    Future<ProviderContainer> containerWith(Map<String, Object> saved) async {
      SharedPreferences.setMockInitialValues(saved);
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [preferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('nothing saved: follow the device', () async {
      final container = await containerWith({});
      expect(container.read(localeProvider), isNull);
    });

    test('a saved choice is used at start-up', () async {
      final container = await containerWith({'locale': 'tr'});
      expect(container.read(localeProvider), const Locale('tr'));
    });

    test(
      'choosing a language saves it, choosing device language clears it',
      () async {
        final container = await containerWith({});
        final prefs = container.read(preferencesProvider)!;

        container.read(localeProvider.notifier).setLocale(const Locale('en'));
        expect(prefs.getString('locale'), 'en');

        container.read(localeProvider.notifier).setLocale(null);
        expect(prefs.getString('locale'), isNull);
      },
    );

    test('an unknown saved value is ignored', () async {
      final container = await containerWith({'locale': 'de'});
      expect(container.read(localeProvider), isNull);
    });
  });
}

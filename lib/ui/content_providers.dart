import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/asset_content_repository.dart';
import '../data/content_repository.dart';
import '../domain/zodiac.dart';
import 'locale_provider.dart';

/// Where content comes from. Tests override it with a fake.
final contentRepositoryProvider = Provider<ContentRepository>(
  (ref) => AssetContentRepository(rootBundle),
);

/// "Now". Tests override it to control time.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Today's local calendar day (time is always 00:00).
///
/// Refreshes itself:
/// - at midnight, if the app is open then;
/// - when the app comes back to the screen, because timers may not run
///   while the phone sleeps.
final todayProvider = Provider<DateTime>((ref) {
  final now = ref.watch(clockProvider)();
  final today = DateTime(now.year, now.month, now.day);

  final nextMidnight = DateTime(now.year, now.month, now.day + 1);
  final timer = Timer(nextMidnight.difference(now), ref.invalidateSelf);
  ref.onDispose(timer.cancel);

  final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(lifecycle.dispose);

  return today;
});

/// 'tr' or 'en': the language the app is shown in.
/// The settings choice if there is one, otherwise the device language.
final appLanguageProvider = Provider<String>((ref) {
  final chosen = ref.watch(localeProvider);
  return (chosen ?? resolveLocale(PlatformDispatcher.instance.locale))
      .languageCode;
});

/// Today's text for a sign, in the app language.
final dailyHoroscopeProvider = FutureProvider.family<String, ZodiacSign>(
  (ref, sign) => ref
      .watch(contentRepositoryProvider)
      .dailyHoroscope(
        sign: sign,
        date: ref.watch(todayProvider),
        lang: ref.watch(appLanguageProvider),
      ),
);

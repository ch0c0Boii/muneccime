import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const supportedLocales = [Locale('en'), Locale('tr')];
const fallbackLocale = Locale('en');

/// Maps the device language to one the app supports.
/// Only the language matters (tr_TR -> tr); anything else becomes English.
Locale resolveLocale(Locale? device) {
  for (final locale in supportedLocales) {
    if (locale.languageCode == device?.languageCode) return locale;
  }
  return fallbackLocale;
}

/// Phone storage for small settings. Filled in main(); null in tests
/// that don't care, and then nothing is saved.
final preferencesProvider = Provider<SharedPreferences?>((ref) => null);

/// The language the user picked in settings. `null` = follow the device.
/// The choice is kept on the phone, so it survives restarts.
class LocaleNotifier extends Notifier<Locale?> {
  static const _key = 'locale';

  @override
  Locale? build() {
    final saved = ref.watch(preferencesProvider)?.getString(_key);
    for (final locale in supportedLocales) {
      if (locale.languageCode == saved) return locale;
    }
    return null; // nothing saved, or a value we don't know
  }

  void setLocale(Locale? locale) {
    state = locale;
    final prefs = ref.read(preferencesProvider);
    if (locale == null) {
      prefs?.remove(_key);
    } else {
      prefs?.setString(_key, locale.languageCode);
    }
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale?>(
  LocaleNotifier.new,
);

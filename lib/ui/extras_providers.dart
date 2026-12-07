import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/moon_phase.dart';
import '../domain/sign_profile.dart';
import '../domain/zodiac.dart';
import 'content_providers.dart';

/// Reads `assets/content/<app language>/<name>.json`.
Future<Map<String, dynamic>> _load(Ref ref, String name) async {
  final lang = ref.watch(appLanguageProvider);
  final raw = await rootBundle.loadString('assets/content/$lang/$name.json');
  return jsonDecode(raw) as Map<String, dynamic>;
}

/// Profile of every sign, in the app language.
final signProfilesProvider = FutureProvider<Map<ZodiacSign, SignProfile>>((
  ref,
) async {
  final json = await _load(ref, 'signs');
  return {
    for (final sign in ZodiacSign.values)
      sign: SignProfile.fromJson(json[sign.name] as Map<String, dynamic>),
  };
});

/// Compatibility text per element pair key (see `elementPairKey`).
final compatibilityTextsProvider = FutureProvider<Map<String, String>>((
  ref,
) async {
  final json = await _load(ref, 'compatibility');
  return json.cast<String, String>();
});

/// Name and short reading of each moon phase.
final moonTextsProvider =
    FutureProvider<Map<MoonPhase, ({String name, String text})>>((ref) async {
      final json = await _load(ref, 'moon');
      return {
        for (final phase in MoonPhase.values)
          phase: (
            name: json[phase.name]['name'] as String,
            text: json[phase.name]['text'] as String,
          ),
      };
    });

/// How far into its cycle the moon is today (measured at local noon),
/// 0 = new, 0.5 = full. Changes at midnight together with [todayProvider].
final moonTodayProvider = Provider<double>((ref) {
  final day = ref.watch(todayProvider);
  return moonCycleFraction(DateTime(day.year, day.month, day.day, 12));
});

/// Personal texts for special sign pairs (opposites and same-sign),
/// keyed by `signPairKey`. Other pairs use the element pair text.
final specialPairTextsProvider = FutureProvider<Map<String, String>>((
  ref,
) async {
  final json = await _load(ref, 'pairs');
  return json.cast<String, String>();
});

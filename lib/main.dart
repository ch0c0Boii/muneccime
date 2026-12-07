import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'ui/locale_provider.dart';

Future<void> main() async {
  // Flutter must be ready before we call native code (Firebase) from main().
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // ProviderScope stores the state of all Riverpod providers.
  // Loaded before the first frame, so a saved language is used at once.
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [preferencesProvider.overrideWithValue(prefs)],
      child: const HoroscopeApp(),
    ),
  );
}

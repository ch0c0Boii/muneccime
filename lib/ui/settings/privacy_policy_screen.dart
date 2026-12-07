import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../content_providers.dart';

/// The policy text in the app language, from assets/legal/.
/// (When there is a website, the same text can be published there.)
final privacyPolicyProvider = FutureProvider<String>((ref) {
  final lang = ref.watch(appLanguageProvider);
  return rootBundle.loadString('assets/legal/privacy_$lang.txt');
});

class PrivacyPolicyScreen extends ConsumerWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final text = ref.watch(privacyPolicyProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.privacyPolicy)),
      body: switch (text) {
        AsyncData(:final value) => SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: SelectableText(value),
        ),
        AsyncError() => Center(child: Text(l.contentLoadError)),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/zodiac.dart';
import '../../l10n/app_localizations.dart';
import '../content_providers.dart';
import '../theme.dart';
import '../widgets/disclaimer_footer.dart';
import 'sign_profile_section.dart';
import 'zodiac_badge.dart';
import 'zodiac_names.dart';

/// Today's horoscope for one sign.
class HoroscopeScreen extends ConsumerWidget {
  const HoroscopeScreen(this.sign, {super.key});

  final ZodiacSign sign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);
    final text = ref.watch(dailyHoroscopeProvider(sign));

    return Scaffold(
      appBar: AppBar(title: Text(zodiacName(l, sign))),
      bottomNavigationBar: const DisclaimerFooter(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Center(child: ZodiacBadge(sign, size: 110)),
            const SizedBox(height: 16),
            Text(
              MaterialLocalizations.of(context).formatFullDate(today),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                color: AppColors.mist,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 20),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.todaysReadingTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    switch (text) {
                      AsyncData(:final value) => Text(
                        value,
                        style: readingStyle(context),
                      ),
                      AsyncError() => Text(l.contentLoadError),
                      _ => const Center(child: CircularProgressIndicator()),
                    },
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SignProfileSection(sign),
          ],
        ),
      ),
    );
  }
}

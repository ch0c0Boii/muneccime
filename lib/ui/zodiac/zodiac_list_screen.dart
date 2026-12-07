import 'package:material_ui/material_ui.dart';

import '../../domain/zodiac.dart';
import '../../l10n/app_localizations.dart';
import 'horoscope_screen.dart';
import 'zodiac_badge.dart';
import 'zodiac_names.dart';

/// The 12 signs as a grid of medallions. Tapping one opens its horoscope.
class ZodiacListScreen extends StatelessWidget {
  const ZodiacListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l.zodiacSignsButton)),
      body: GridView.count(
        crossAxisCount: 3,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.82,
        children: [
          for (final sign in ZodiacSign.values)
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => HoroscopeScreen(sign),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ZodiacBadge(sign, size: 60),
                    const SizedBox(height: 12),
                    Text(
                      zodiacName(l, sign),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/glow_badge.dart';

/// Coffee reading, work in progress: for now only says what is coming.
/// No photo is taken and no reading is made yet.
class CoffeeScreen extends StatelessWidget {
  const CoffeeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l.coffeeTitle)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                const GlowBadge(
                  size: 120,
                  child: Icon(Icons.coffee, size: 56, color: AppColors.silver),
                ),
                const SizedBox(height: 28),
                Text(
                  l.coffeeComingSoonText,
                  textAlign: TextAlign.center,
                  style: readingStyle(context),
                ),
                const SizedBox(height: 20),
                Text(
                  l.coffeeComingSoonNote,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.lilac,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// "For entertainment purposes only." as a small, faded line at the very
/// bottom of the screen. Present, but out of the way.
/// Use as `Scaffold.bottomNavigationBar`.
class DisclaimerFooter extends StatelessWidget {
  const DisclaimerFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
        child: Text(
          AppLocalizations.of(context).entertainmentDisclaimer,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
    );
  }
}

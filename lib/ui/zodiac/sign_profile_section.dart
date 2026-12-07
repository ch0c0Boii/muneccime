import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/zodiac.dart';
import '../../l10n/app_localizations.dart';
import '../extras_providers.dart';
import '../theme.dart';
import 'zodiac_names.dart';

/// Fixed facts about a sign: dates, element, planet, a short portrait,
/// strengths and weaknesses, and lucky colour / number / stone.
class SignProfileSection extends ConsumerWidget {
  const SignProfileSection(this.sign, {super.key});

  final ZodiacSign sign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final profile = ref.watch(signProfilesProvider).value?[sign];
    if (profile == null) return const SizedBox.shrink();

    final locale = Localizations.localeOf(context).toLanguageTag();
    String day(MonthDay d) =>
        DateFormat.MMMMd(locale).format(DateTime(2001, d.month, d.day));

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionTitle(l.signProfileTitle),
            const SizedBox(height: 12),
            _Fact(l.datesLabel, '${day(sign.firstDay)} – ${day(sign.lastDay)}'),
            _Fact(l.elementLabel, elementName(l, sign.element)),
            _Fact(l.planetLabel, profile.planet),
            const SizedBox(height: 12),
            Text(profile.about, style: readingStyle(context)),
            const SizedBox(height: 20),
            Text(l.strengthsLabel, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            _Chips(profile.strengths, color: AppColors.lilac),
            const SizedBox(height: 16),
            Text(l.weaknessesLabel, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            _Chips(profile.weaknesses, color: AppColors.rose),
            const SizedBox(height: 20),
            Row(
              children: [
                _Lucky(
                  icon: Icons.palette_outlined,
                  label: l.luckyColorLabel,
                  value: profile.luckyColor,
                ),
                _Lucky(
                  icon: Icons.tag,
                  label: l.luckyNumberLabel,
                  value: '${profile.luckyNumber}',
                ),
                _Lucky(
                  icon: Icons.diamond_outlined,
                  label: l.luckyStoneLabel,
                  value: profile.luckyStone,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Section heading with a thin line after it.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(text, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(width: 12),
        Expanded(
          child: Divider(color: AppColors.silver.withValues(alpha: 0.25)),
        ),
      ],
    );
  }
}

/// "Label ........ value" on one line.
class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.mist),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips(this.items, {required this.color});

  final List<String> items;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in items)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withValues(alpha: 0.4)),
            ),
            child: Text(item, style: Theme.of(context).textTheme.bodyMedium),
          ),
      ],
    );
  }
}

/// One lucky item: icon, small label, value. Three share a row.
class _Lucky extends StatelessWidget {
  const _Lucky({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppColors.silver),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(color: AppColors.mist),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}

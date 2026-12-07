import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/compatibility.dart';
import '../../domain/zodiac.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_providers.dart';
import '../extras_providers.dart';
import '../theme.dart';
import '../widgets/disclaimer_footer.dart';
import '../zodiac/zodiac_badge.dart';
import '../zodiac/zodiac_names.dart';

/// Pick two signs and see how well they match.
/// The left sign starts as the user's own sign.
class CompatibilityScreen extends ConsumerStatefulWidget {
  const CompatibilityScreen({super.key});

  @override
  ConsumerState<CompatibilityScreen> createState() =>
      _CompatibilityScreenState();
}

class _CompatibilityScreenState extends ConsumerState<CompatibilityScreen> {
  ZodiacSign? _left;
  ZodiacSign? _right;

  Future<void> _choose({required bool left}) async {
    final picked = await showModalBottomSheet<ZodiacSign>(
      context: context,
      backgroundColor: AppColors.plum,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const _SignPicker(),
    );
    if (picked != null) {
      setState(() => left ? _left = picked : _right = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final left = _left ?? ref.watch(profileProvider).value?.sign;
    final right = _right;
    final texts = ref.watch(compatibilityTextsProvider).value;
    final pairTexts = ref.watch(specialPairTextsProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l.compatibilityTitle)),
      bottomNavigationBar: const DisclaimerFooter(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _SignSlot(
                key: const Key('compat-left'),
                sign: left,
                onTap: () => _choose(left: true),
              ),
              const Icon(Icons.favorite, color: AppColors.rose, size: 28),
              _SignSlot(
                key: const Key('compat-right'),
                sign: right,
                onTap: () => _choose(left: false),
              ),
            ],
          ),
          if (left != null && right != null) ...[
            const SizedBox(height: 28),
            Center(child: _ScoreRing(score: compatibilityScore(left, right))),
            const SizedBox(height: 12),
            Text(
              '${elementName(l, left.element)} + '
              '${elementName(l, right.element)}',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.mist,
              ),
            ),
            const SizedBox(height: 20),
            if (texts != null)
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    // Opposite and same-sign pairs have their own text.
                    pairTexts?[signPairKey(left, right)] ??
                        texts[elementPairKey(left, right)]!,
                    style: readingStyle(context),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// A medallion with the sign's name under it, or an empty "?" slot.
class _SignSlot extends StatelessWidget {
  const _SignSlot({super.key, required this.sign, required this.onTap});

  final ZodiacSign? sign;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final sign = this.sign;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            if (sign != null)
              ZodiacBadge(sign, size: 100)
            else
              Container(
                width: 100,
                height: 100,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.silver.withValues(alpha: 0.5),
                  ),
                ),
                child: const Icon(Icons.add, size: 36, color: AppColors.silver),
              ),
            const SizedBox(height: 10),
            Text(
              sign == null ? l.chooseSign : zodiacName(l, sign),
              style: theme.textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}

/// The score as a big number inside a lilac ring.
class _ScoreRing extends StatelessWidget {
  const _ScoreRing({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: score / 100),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => SizedBox.square(
        dimension: 140,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: value,
              strokeWidth: 8,
              strokeCap: StrokeCap.round,
              color: AppColors.lilac,
              backgroundColor: AppColors.plumHigh,
            ),
            Center(
              child: Text(
                '$score%',
                key: const Key('compat-score'),
                style: Theme.of(context).textTheme.displaySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet with the 12 signs; pops the chosen one.
class _SignPicker extends StatelessWidget {
  const _SignPicker();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.chooseSign, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 0.8,
              children: [
                for (final sign in ZodiacSign.values)
                  InkWell(
                    key: Key('compat-pick-${sign.name}'),
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => Navigator.of(context).pop(sign),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ZodiacBadge(sign, size: 52),
                        const SizedBox(height: 6),
                        Text(
                          zodiacName(l, sign),
                          style: Theme.of(context).textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

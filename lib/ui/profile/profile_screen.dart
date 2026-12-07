import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/moon_phase.dart';
import '../../domain/user_profile.dart';
import '../../domain/zodiac.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_providers.dart';
import '../coffee/coffee_screen.dart';
import '../compatibility/compatibility_screen.dart';
import '../extras_providers.dart';
import '../settings/settings_screen.dart';
import '../tarot/tarot_providers.dart';
import '../tarot/tarot_screen.dart';
import '../theme.dart';
import '../widgets/app_wordmark.dart';
import '../widgets/glow_badge.dart';
import '../widgets/moon_glyph.dart';
import '../zodiac/horoscope_screen.dart';
import '../zodiac/zodiac_badge.dart';
import '../zodiac/zodiac_list_screen.dart';
import '../zodiac/zodiac_names.dart';

/// Home screen after sign-in: a greeting, the user's own sign as a big
/// card (opens today's reading), and tiles for the sign list and tarot.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _open(BuildContext context, Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // Right after sign-up the profile document may still be on its way.
    final profile = ref.watch(profileProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const AppWordmark(),
        actions: [
          IconButton(
            tooltip: l.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _open(context, const SettingsScreen()),
          ),
        ],
      ),
      body: profile == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Text(
                  l.helloUser(profile.fullName),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                _MySignCard(
                  profile: profile,
                  onTap: () => _open(context, HoroscopeScreen(profile.sign)),
                ),
                const SizedBox(height: 16),
                // The four features as a 2 x 2 grid, so a normal phone
                // shows all of them without scrolling.
                _TileRow(
                  left: _MenuTile(
                    key: const Key('home-signs'),
                    picture: const _SignsPicture(),
                    title: l.zodiacSignsButton,
                    hint: l.homeSignsHint,
                    onTap: () => _open(context, const ZodiacListScreen()),
                  ),
                  right: _MenuTile(
                    key: const Key('home-tarot'),
                    picture: const _TarotPicture(),
                    title: l.tarotTitle,
                    hint: l.homeTarotHint,
                    onTap: () => _open(context, const TarotScreen()),
                  ),
                ),
                const SizedBox(height: 16),
                _TileRow(
                  left: _MenuTile(
                    key: const Key('home-compatibility'),
                    picture: const _CompatibilityPicture(),
                    title: l.compatibilityTitle,
                    hint: l.homeCompatibilityHint,
                    onTap: () => _open(context, const CompatibilityScreen()),
                  ),
                  // Work in progress: only a "coming soon" page for now.
                  right: _MenuTile(
                    key: const Key('home-coffee'),
                    picture: const GlowBadge(
                      size: 60,
                      child: Icon(
                        Icons.coffee,
                        size: 30,
                        color: AppColors.silver,
                      ),
                    ),
                    title: l.coffeeTitle,
                    hint: l.homeCoffeeHint,
                    badge: l.comingSoon,
                    onTap: () => _open(context, const CoffeeScreen()),
                  ),
                ),
                const SizedBox(height: 16),
                const _MoonCard(),
              ],
            ),
    );
  }
}

/// Today's moon phase: a drawn moon, its name and a short reading.
class _MoonCard extends ConsumerWidget {
  const _MoonCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final fraction = ref.watch(moonTodayProvider);
    final phase = moonPhaseForFraction(fraction);
    final texts = ref.watch(moonTextsProvider).value;
    final moon = texts?[phase];

    return Card(
      key: const Key('home-moon'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MoonGlyph(cycleFraction: fraction, size: 48),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.todaysMoon,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.mist,
                      letterSpacing: 1.5,
                    ),
                  ),
                  if (moon != null) ...[
                    const SizedBox(height: 2),
                    Text(moon.name, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 6),
                    Text(
                      moon.text,
                      style: readingStyle(context).copyWith(fontSize: 17),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two equal tiles side by side, as tall as the taller one.
class _TileRow extends StatelessWidget {
  const _TileRow({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: left),
          const SizedBox(width: 16),
          Expanded(child: right),
        ],
      ),
    );
  }
}

/// Small rounded label, like "Coming soon".
class _SoonBadge extends StatelessWidget {
  const _SoonBadge(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: AppColors.lilac.withValues(alpha: 0.18),
        border: Border.all(color: AppColors.lilac.withValues(alpha: 0.6)),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: AppColors.lilac),
      ),
    );
  }
}

/// Two sign medallions joined by a heart.
class _CompatibilityPicture extends StatelessWidget {
  const _CompatibilityPicture();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 110,
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(left: 0, child: ZodiacBadge(ZodiacSign.gemini, size: 48)),
          Positioned(right: 0, child: ZodiacBadge(ZodiacSign.libra, size: 48)),
          Icon(Icons.favorite, size: 22, color: AppColors.rose),
        ],
      ),
    );
  }
}

/// The user's own sign: medallion on the left; name, birth date and
/// the way to today's reading on the right.
class _MySignCard extends StatelessWidget {
  const _MySignCard({required this.profile, required this.onTap});

  final UserProfile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final birthDate = MaterialLocalizations.of(context)
        .formatMediumDate(profile.birthDate);

    return Card(
      key: const Key('home-my-sign'),
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              ZodiacBadge(profile.sign, size: 88),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.yourSign,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.mist,
                        letterSpacing: 2,
                      ),
                    ),
                    Text(
                      zodiacName(l, profile.sign),
                      style: theme.textTheme.headlineMedium,
                    ),
                    Text(
                      birthDate,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.mist,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            l.todaysReading,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: AppColors.lilac,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward,
                          size: 18,
                          color: AppColors.lilac,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A square-ish menu card: a small picture on top, title and hint below.
class _MenuTile extends StatelessWidget {
  const _MenuTile({
    super.key,
    required this.picture,
    required this.title,
    required this.hint,
    required this.onTap,
    this.badge,
  });

  final Widget picture;
  final String title;
  final String hint;
  final VoidCallback onTap;

  /// Optional small label in the top corner, e.g. "Coming soon".
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 20, 14, 16),
              child: Column(
                children: [
                  SizedBox(
                    height: 84,
                    // Narrow phones: shrink the picture instead of
                    // letting it spill out of the tile.
                    child: FittedBox(fit: BoxFit.scaleDown, child: picture),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    hint,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.mist,
                    ),
                  ),
                ],
              ),
            ),
            if (badge != null)
              Positioned(top: 8, right: 8, child: _SoonBadge(badge!)),
          ],
        ),
      ),
    );
  }
}

/// Three small sign medallions, the middle one a little higher.
class _SignsPicture extends StatelessWidget {
  const _SignsPicture();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ZodiacBadge(ZodiacSign.leo, size: 38),
        SizedBox(width: 6),
        Padding(
          padding: EdgeInsets.only(bottom: 22),
          child: ZodiacBadge(ZodiacSign.pisces, size: 46),
        ),
        SizedBox(width: 6),
        ZodiacBadge(ZodiacSign.libra, size: 38),
      ],
    );
  }
}

/// Three real cards fanned out like a hand.
class _TarotPicture extends StatelessWidget {
  const _TarotPicture();

  @override
  Widget build(BuildContext context) {
    Widget card(int id, double turn, double dx) => Transform.translate(
      offset: Offset(dx, 0),
      child: Transform.rotate(
        angle: turn,
        alignment: Alignment.bottomCenter,
        child: Container(
          width: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: AppColors.silver.withValues(alpha: 0.6)),
            boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 6)],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Image.asset(
              tarotImagePath(id),
              height: 80,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );

    return Stack(
      alignment: Alignment.center,
      children: [
        card(18, -0.28, -26), // The Moon
        card(19, 0.28, 26), // The Sun
        card(17, 0, 0), // The Star
      ],
    );
  }
}

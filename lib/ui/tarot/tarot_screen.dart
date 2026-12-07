import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/tarot_usage_repository.dart';
import '../../domain/saved_reading.dart';
import '../../domain/tarot_card.dart';
import '../../domain/tarot_draw.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_providers.dart';
import '../content_providers.dart';
import '../theme.dart';
import '../widgets/disclaimer_footer.dart';
import 'card_back.dart';
import 'saved_readings_screen.dart';
import 'tarot_providers.dart';

/// Draw 1 or 3 cards, read the meanings, save the reading.
class TarotScreen extends ConsumerStatefulWidget {
  const TarotScreen({super.key});

  @override
  ConsumerState<TarotScreen> createState() => _TarotScreenState();
}

class _TarotScreenState extends ConsumerState<TarotScreen> {
  int _count = 3;

  /// The current draw. Its id is made here, so saving it again can only
  /// overwrite the same record.
  SavedReading? _reading;

  /// True from the first tap on Save until the answer comes back.
  bool _saving = false;

  /// True when the current draw is already saved.
  bool _saved = false;

  /// Indexes of the cards the user has turned face up.
  final Set<int> _revealed = {};

  /// True while the deck is being shuffled (before the cards are dealt).
  bool _shuffling = false;

  /// True while today's count is being checked (before the shuffle).
  bool _checking = false;

  /// Uses one of today's readings, then starts the shuffle; [_deal] runs
  /// when it is over. If the count cannot be checked, nothing is drawn.
  Future<void> _draw() async {
    if (_checking) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _checking = true);
    try {
      final uid = ref.read(authStateProvider).value;
      if (uid == null) throw StateError('not signed in');
      await ref
          .read(tarotUsageRepositoryProvider)
          .use(
            uid,
            day: dayKey(ref.read(todayProvider)),
            limit: dailyTarotLimit,
          );
      if (!mounted) return;
      setState(() {
        _shuffling = true;
        _reading = null;
        _revealed.clear();
      });
    } on DailyLimitReached {
      // The live count shows the limit notice by itself.
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.tarotUsageError)));
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  void _deal() {
    if (!mounted) return;
    final ids = drawCards(count: _count, random: ref.read(randomProvider));
    setState(() {
      _reading = SavedReading(
        id: newReadingId(),
        createdAt: ref.read(clockProvider)(),
        cards: [
          for (var i = 0; i < ids.length; i++)
            DrawnCard(
              cardId: ids[i],
              position: ids.length == 3 ? threeCardPositions[i] : null,
            ),
        ],
      );
      _saved = false;
      _shuffling = false;
      _revealed.clear();
    });
  }

  Future<void> _save() async {
    final reading = _reading;
    // The second tap of a double tap stops here.
    if (reading == null || _saving || _saved) return;

    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      final uid = ref.read(authStateProvider).value;
      if (uid == null) throw StateError('not signed in');
      await ref.read(readingsRepositoryProvider).save(uid, reading);
      if (!mounted) return;
      // Only mark saved if the user hasn't drawn again meanwhile.
      if (identical(_reading, reading)) setState(() => _saved = true);
      messenger.showSnackBar(SnackBar(content: Text(l.readingSaved)));
    } catch (_) {
      // Network or permission problem: tell the user, keep the draw,
      // let them try again.
      messenger.showSnackBar(SnackBar(content: Text(l.saveFailed)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final deck = ref.watch(tarotDeckProvider);
    // Keeps the signed-in uid loaded for _save.
    ref.watch(authStateProvider);
    final reading = _reading;
    final used = ref.watch(tarotUsedTodayProvider).value ?? 0;
    final limitReached = used >= dailyTarotLimit;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.tarotTitle),
        actions: [
          IconButton(
            tooltip: l.savedReadingsTitle,
            icon: const Icon(Icons.bookmarks_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const SavedReadingsScreen(),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const DisclaimerFooter(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(l.tarotHint, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 16),
            SegmentedButton<int>(
              segments: [
                ButtonSegment(
                  value: 1,
                  label: Text(l.oneCard, key: const Key('tarot-count-1')),
                ),
                ButtonSegment(
                  value: 3,
                  label: Text(l.threeCards, key: const Key('tarot-count-3')),
                ),
              ],
              selected: {_count},
              onSelectionChanged: (s) => setState(() => _count = s.single),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const Key('tarot-draw'),
              icon: const Icon(Icons.style),
              label: Text(l.drawCardsButton),
              onPressed:
                  deck.hasValue &&
                      !_saving &&
                      !_shuffling &&
                      !_checking &&
                      !limitReached
                  ? _draw
                  : null,
            ),
            const SizedBox(height: 12),
            if (limitReached)
              const _LimitNotice()
            else
              Text(
                l.tarotLeftToday(dailyTarotLimit - used, dailyTarotLimit),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.mist,
                ),
              ),
            if (deck case AsyncError())
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(l.contentLoadError),
              ),
            if (_shuffling) ...[
              const SizedBox(height: 32),
              _ShuffleDeck(key: const Key('tarot-shuffle'), onDone: _deal),
            ],
            if (reading != null && deck.value != null) ...[
              const SizedBox(height: 24),
              for (final (i, card) in reading.cards.indexed)
                TarotCardView(
                  key: Key('tarot-card-$i'),
                  card: deck.value![card.cardId],
                  position: card.position,
                  revealed: _revealed.contains(i),
                  onReveal: () => setState(() => _revealed.add(i)),
                ),
              // Saving makes sense only once the whole reading is seen.
              if (_revealed.length == reading.cards.length) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  key: const Key('tarot-save'),
                  onPressed: _saving || _saved ? null : _save,
                  icon: _saving
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          _saved ? Icons.check : Icons.bookmark_add_outlined,
                        ),
                  label: Text(_saved ? l.readingSaved : l.saveReading),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// One card: position label (if any), name, and the text for that
/// position (the general meaning when there is no position).
///
/// A face-down card ([revealed] false) shows its back and a hint; tapping
/// it calls [onReveal], and the card turns over with a short animation.
/// The saved readings screen uses it face up.
class TarotCardView extends StatelessWidget {
  const TarotCardView({
    super.key,
    required this.card,
    this.position,
    this.revealed = true,
    this.onReveal,
  });

  final TarotCard card;

  /// 'past', 'present', 'future' or null.
  final String? position;

  final bool revealed;
  final VoidCallback? onReveal;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final label = positionLabel(l, position);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: revealed ? null : onReveal,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _FlippingPicture(cardId: card.id, faceUp: revealed),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (label != null)
                            Text(
                              label,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.primary,
                                letterSpacing: 2,
                              ),
                            ),
                          const SizedBox(height: 4),
                          if (revealed)
                            Text(
                              card.name,
                              style: theme.textTheme.headlineSmall,
                            )
                          else
                            Row(
                              children: [
                                Icon(
                                  Icons.touch_app_outlined,
                                  size: 18,
                                  color: AppColors.mist,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    l.tapToReveal,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: AppColors.mist,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (revealed) ...[
                  const SizedBox(height: 16),
                  Text(card.textFor(position), style: readingStyle(context)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The card picture that turns over (around its vertical axis) from
/// its back to its face when [faceUp] becomes true.
class _FlippingPicture extends StatelessWidget {
  const _FlippingPicture({required this.cardId, required this.faceUp});

  final int cardId;
  final bool faceUp;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: faceUp ? 1 : 0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
      builder: (context, turn, _) {
        // First half of the turn shows the back, second half the face.
        final showFace = turn >= 0.5;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012) // a little perspective
            ..rotateY(pi * turn + (showFace ? pi : 0)),
          child: _CardFrame(
            child: showFace
                ? Image.asset(tarotImagePath(cardId), fit: BoxFit.cover)
                : const CardBack(),
          ),
        );
      },
    );
  }
}

/// Rounded corners, a thin silver edge and a soft lilac glow.
class _CardFrame extends StatelessWidget {
  const _CardFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.silver.withValues(alpha: 0.6)),
        boxShadow: [
          BoxShadow(
            color: AppColors.lilac.withValues(alpha: 0.25),
            blurRadius: 18,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: AspectRatio(aspectRatio: 357 / 600, child: child),
      ),
    );
  }
}

/// A few card backs sliding through each other, like hands shuffling a
/// deck. Plays once (about a second), then calls [onDone].
class _ShuffleDeck extends StatefulWidget {
  const _ShuffleDeck({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<_ShuffleDeck> createState() => _ShuffleDeckState();
}

class _ShuffleDeckState extends State<_ShuffleDeck>
    with SingleTickerProviderStateMixin {
  static const _cards = 5;

  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          // Spread grows and shrinks again, so the deck starts and ends
          // as one neat pile.
          final spread = sin(pi * t);
          return Stack(
            alignment: Alignment.center,
            children: [
              for (var i = 0; i < _cards; i++)
                Transform.translate(
                  offset: Offset(
                    sin(2 * pi * (2 * t) + i * 1.3) *
                        70 *
                        spread *
                        (i.isEven ? 1 : -1),
                    -i * 2.0,
                  ),
                  child: Transform.rotate(
                    angle: sin(2 * pi * t + i) * 0.12 * spread,
                    child: const SizedBox(
                      width: 100,
                      child: _CardFrame(child: CardBack()),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Shown when today's readings are used up: a gentle message and the
/// time left until midnight, refreshed every half minute.
class _LimitNotice extends ConsumerStatefulWidget {
  const _LimitNotice();

  @override
  ConsumerState<_LimitNotice> createState() => _LimitNoticeState();
}

class _LimitNoticeState extends ConsumerState<_LimitNotice> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(
      const Duration(seconds: 30),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = ref.watch(clockProvider)();
    final left = DateTime(now.year, now.month, now.day + 1).difference(now);

    return Card(
      key: const Key('tarot-limit'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(
              Icons.nights_stay_outlined,
              color: AppColors.lilac,
              size: 32,
            ),
            const SizedBox(height: 12),
            Text(
              l.tarotLimitReached,
              textAlign: TextAlign.center,
              style: readingStyle(context),
            ),
            const SizedBox(height: 8),
            Text(
              l.tarotNextReadingIn(left.inHours, left.inMinutes % 60),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: AppColors.mist),
            ),
          ],
        ),
      ),
    );
  }
}

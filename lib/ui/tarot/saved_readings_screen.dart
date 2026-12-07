import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/saved_reading.dart';
import '../../domain/tarot_card.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_providers.dart';
import 'tarot_providers.dart';
import 'tarot_screen.dart';

/// The user's saved readings. Each one can be opened or deleted.
/// Card names and meanings come from the deck in the current language.
class SavedReadingsScreen extends ConsumerWidget {
  const SavedReadingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final readings = ref.watch(savedReadingsProvider);
    final deck = ref.watch(tarotDeckProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l.savedReadingsTitle)),
      body: switch (readings) {
        AsyncData(:final value) when value.isEmpty => Center(
          child: Text(l.noSavedReadings),
        ),
        AsyncData(:final value) when deck != null => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final reading in value)
              _ReadingTile(reading: reading, deck: deck),
          ],
        ),
        AsyncError() => Center(child: Text(l.contentLoadError)),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _ReadingTile extends ConsumerWidget {
  const _ReadingTile({required this.reading, required this.deck});

  final SavedReading reading;
  final List<TarotCard> deck;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.deleteReadingQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.deleteButton),
          ),
        ],
      ),
    );
    if (sure != true) return;

    try {
      final uid = ref.read(authStateProvider).value;
      if (uid == null) throw StateError('not signed in');
      await ref.read(readingsRepositoryProvider).delete(uid, reading.id);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.deleteFailed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final when =
        '${material.formatMediumDate(reading.createdAt)}  '
        '${material.formatTimeOfDay(TimeOfDay.fromDateTime(reading.createdAt))}';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        title: Text(when),
        subtitle: Text(
          reading.cards.map((c) => deck[c.cardId].name).join(' · '),
        ),
        trailing: IconButton(
          tooltip: l.deleteButton,
          icon: const Icon(Icons.delete_outline),
          onPressed: () => _delete(context, ref),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        children: [
          for (final card in reading.cards)
            TarotCardView(card: deck[card.cardId], position: card.position),
        ],
      ),
    );
  }
}

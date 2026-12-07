import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/auth_repository.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_providers.dart';
import '../locale_provider.dart';
import 'privacy_policy_screen.dart';

/// Language, privacy policy, sign out, delete account.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  /// After sign-out or deletion the app's first screen becomes the login
  /// screen by itself; we only close the pages opened on top of it.
  void _backToStart(BuildContext context) =>
      Navigator.of(context).popUntil((route) => route.isFirst);

  Future<void> _deleteAccount(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _DeleteAccountDialog(),
    );
    if (deleted == true && context.mounted) {
      _backToStart(context);
      messenger.showSnackBar(SnackBar(content: Text(l.accountDeleted)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final chosen = ref.watch(localeProvider);

    // Language names are written in their own language on purpose.
    final options = <(Locale?, String)>[
      (null, l.deviceLanguage),
      (const Locale('tr'), 'Türkçe'),
      (const Locale('en'), 'English'),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              l.languageSection,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          for (final (locale, label) in options)
            ListTile(
              title: Text(label),
              trailing: chosen == locale
                  ? Icon(Icons.check, color: theme.colorScheme.primary)
                  : null,
              onTap: () => ref.read(localeProvider.notifier).setLocale(locale),
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(l.privacyPolicy),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PrivacyPolicyScreen(),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(l.signOut),
            onTap: () async {
              await ref.read(authRepositoryProvider).signOut();
              if (context.mounted) _backToStart(context);
            },
          ),
          ListTile(
            leading: Icon(Icons.delete_forever, color: theme.colorScheme.error),
            title: Text(
              l.deleteAccount,
              style: TextStyle(color: theme.colorScheme.error),
            ),
            onTap: () => _deleteAccount(context),
          ),
        ],
      ),
    );
  }
}

/// Asks for the password, then deletes. Errors are shown inside the
/// dialog so the user can retype. Pops `true` when the account is gone.
class _DeleteAccountDialog extends ConsumerStatefulWidget {
  const _DeleteAccountDialog();

  @override
  ConsumerState<_DeleteAccountDialog> createState() =>
      _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends ConsumerState<_DeleteAccountDialog> {
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_busy || _password.text.isEmpty) return;
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .deleteAccount(password: _password.text);
      if (mounted) Navigator.of(context).pop(true);
    } on AuthFailure catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = authFailureMessage(l, e.code);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final errorColor = Theme.of(context).colorScheme.error;

    return AlertDialog(
      title: Text(l.deleteAccount),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.deleteAccountWarning),
          const SizedBox(height: 16),
          TextField(
            controller: _password,
            obscureText: true,
            enabled: !_busy,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l.passwordLabel,
              errorText: _error,
            ),
            onSubmitted: (_) => _confirm(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: Text(material.cancelButtonLabel),
        ),
        TextButton(
          onPressed: _busy ? null : _confirm,
          style: TextButton.styleFrom(foregroundColor: errorColor),
          child: _busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l.deleteButton),
        ),
      ],
    );
  }
}

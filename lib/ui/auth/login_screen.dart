import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/auth_repository.dart';
import '../widgets/app_wordmark.dart';
import '../../l10n/app_localizations.dart';
import 'auth_providers.dart';
import 'signup_screen.dart';

/// Email + password sign-in, with links to sign-up and password reset.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _show(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _signIn() async {
    if (_busy || !_formKey.currentState!.validate()) return;

    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .signIn(email: _email.text, password: _password.text);
      // Success: the app's first screen switches by itself.
    } on AuthFailure catch (e) {
      if (mounted) _show(authFailureMessage(l, e.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Uses the email already typed in the field.
  Future<void> _resetPassword() async {
    final l = AppLocalizations.of(context);
    if (!looksLikeEmail(_email.text)) {
      _show(l.errorEmailInvalid);
      return;
    }
    try {
      await ref.read(authRepositoryProvider).sendPasswordReset(_email.text);
      if (mounted) _show(l.passwordResetSent);
    } on AuthFailure catch (e) {
      if (mounted) _show(authFailureMessage(l, e.code));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Center(child: AppWordmark(fontSize: 36)),
              const SizedBox(height: 40),
              Text(
                l.signInTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              TextFormField(
                key: const Key('login-email'),
                controller: _email,
                decoration: InputDecoration(labelText: l.emailLabel),
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                textInputAction: TextInputAction.next,
                validator: (v) =>
                    looksLikeEmail(v ?? '') ? null : l.errorEmailInvalid,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('login-password'),
                controller: _password,
                decoration: InputDecoration(labelText: l.passwordLabel),
                obscureText: true,
                onFieldSubmitted: (_) => _signIn(),
                validator: (v) => (v ?? '').length < minPasswordLength
                    ? l.errorPasswordShort
                    : null,
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: _busy ? null : _resetPassword,
                  child: Text(l.forgotPassword),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('login-submit'),
                onPressed: _busy ? null : _signIn,
                child: _busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l.signInButton),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const SignupScreen(),
                        ),
                      ),
                child: Text(l.goToSignUp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/auth_repository.dart';
import '../../l10n/app_localizations.dart';
import 'auth_providers.dart';

/// Sign-up form: full name, email, password (typed twice), birth date.
class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  DateTime? _birthDate;

  /// True while the request is running. Stops double taps from
  /// sending two sign-ups.
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate(FormFieldState<DateTime> field) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(2000, 1, 1),
      // Same limits as the repository check.
      firstDate: DateTime(1900, 1, 1),
      lastDate: DateTime(now.year, now.month, now.day),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked == null) return;
    setState(() => _birthDate = picked);
    field.didChange(picked);
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;

    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .signUp(
            fullName: _name.text,
            email: _email.text,
            password: _password.text,
            birthDate: _birthDate!,
          );
      // Signed in now: the app's first screen switches by itself.
      // Close this page so it doesn't stay on top.
      if (mounted) Navigator.of(context).maybePop();
    } on AuthFailure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(authFailureMessage(l, e.code))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final birthDate = _birthDate;

    return Scaffold(
      appBar: AppBar(title: Text(l.signUpTitle)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              TextFormField(
                key: const Key('signup-name'),
                controller: _name,
                decoration: InputDecoration(labelText: l.fullNameLabel),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? l.errorNameRequired : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('signup-email'),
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
                key: const Key('signup-password'),
                controller: _password,
                decoration: InputDecoration(labelText: l.passwordLabel),
                obscureText: true,
                textInputAction: TextInputAction.next,
                validator: (v) => (v ?? '').length < minPasswordLength
                    ? l.errorPasswordShort
                    : null,
              ),
              const SizedBox(height: 16),
              // Second entry catches a mistyped password before the
              // account is made with it.
              TextFormField(
                key: const Key('signup-password-confirm'),
                controller: _confirmPassword,
                decoration: InputDecoration(labelText: l.confirmPasswordLabel),
                obscureText: true,
                validator: (v) =>
                    v != _password.text ? l.errorPasswordMismatch : null,
              ),
              const SizedBox(height: 16),
              FormField<DateTime>(
                key: const Key('signup-birthdate'),
                validator: (_) =>
                    _birthDate == null ? l.errorBirthDateRequired : null,
                builder: (field) => InkWell(
                  onTap: () => _pickBirthDate(field),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: l.birthDateLabel,
                      errorText: field.errorText,
                      suffixIcon: const Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      birthDate == null
                          ? ''
                          : MaterialLocalizations.of(context)
                                .formatMediumDate(birthDate),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              FilledButton(
                key: const Key('signup-submit'),
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l.signUpButton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

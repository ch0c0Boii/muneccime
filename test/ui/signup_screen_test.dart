import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:horoscopeagalar/app.dart';
import 'package:horoscopeagalar/ui/auth/signup_screen.dart';
import 'package:horoscopeagalar/ui/locale_provider.dart';

/// Field keys the screen must use, so the test can find each field.
const nameField = Key('signup-name');
const emailField = Key('signup-email');
const passwordField = Key('signup-password');
const confirmField = Key('signup-password-confirm');
const submitButton = Key('signup-submit');

void main() {
  Future<void> pumpSignup(WidgetTester tester) async {
    final container = ProviderContainer(
      // English, so the expected error texts below are stable.
      overrides: [localeProvider.overrideWith(() => _English())],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const HoroscopeApp(home: SignupScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(submitButton));
    await tester.tap(find.byKey(submitButton));
    await tester.pumpAndSettle();
  }

  testWidgets('empty name shows an error', (tester) async {
    await pumpSignup(tester);
    await submit(tester);

    expect(find.text('Please enter your name.'), findsOneWidget);
  });

  testWidgets('invalid email shows an error', (tester) async {
    await pumpSignup(tester);
    await tester.enterText(find.byKey(emailField), 'not-an-email');
    await submit(tester);

    expect(find.text('Please enter a valid email.'), findsOneWidget);
  });

  testWidgets('password shorter than 6 characters shows an error', (
    tester,
  ) async {
    await pumpSignup(tester);
    await tester.enterText(find.byKey(passwordField), '12345');
    await submit(tester);

    expect(
      find.text('Password must be at least 6 characters.'),
      findsOneWidget,
    );
  });

  testWidgets('different confirm password shows an error', (tester) async {
    await pumpSignup(tester);
    await tester.enterText(find.byKey(passwordField), '123456');
    await tester.enterText(find.byKey(confirmField), '123465');
    await submit(tester);

    expect(find.text('Passwords do not match.'), findsOneWidget);
  });

  testWidgets('valid fields show none of those errors', (tester) async {
    await pumpSignup(tester);
    await tester.enterText(find.byKey(nameField), 'Ada Yıldız');
    await tester.enterText(find.byKey(emailField), 'ada@example.com');
    await tester.enterText(find.byKey(passwordField), '123456');
    await tester.enterText(find.byKey(confirmField), '123456');
    await submit(tester);

    expect(find.text('Please enter your name.'), findsNothing);
    expect(find.text('Please enter a valid email.'), findsNothing);
    expect(find.text('Password must be at least 6 characters.'), findsNothing);
    expect(find.text('Passwords do not match.'), findsNothing);
  });
}

class _English extends LocaleNotifier {
  @override
  Locale? build() => const Locale('en');
}

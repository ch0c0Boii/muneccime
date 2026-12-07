import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'ui/auth/auth_providers.dart';
import 'ui/auth/login_screen.dart';
import 'ui/locale_provider.dart';
import 'ui/profile/profile_screen.dart';
import 'ui/theme.dart';

/// Root widget of the app.
///
/// [home] lets tests (and later tasks) choose the first screen.
/// When it is null, the screen depends on sign-in ([_AuthGate]).
/// Must be placed under a `ProviderScope`.
class HoroscopeApp extends ConsumerWidget {
  const HoroscopeApp({super.key, this.home});

  final Widget? home;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // null = no choice in settings, so MaterialApp asks the device and
    // localeResolutionCallback maps it to tr or en.
    final chosenLocale = ref.watch(localeProvider);

    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      locale: chosenLocale,
      supportedLocales: supportedLocales,
      // Our own texts + Material/Cupertino/Widgets texts (date picker, OK,
      // Cancel...). The Material ones must come from material_ui: the list
      // generated in AppLocalizations still points to flutter_localizations,
      // which material_ui's MaterialApp doesn't use.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      localeResolutionCallback: (device, _) => resolveLocale(device),
      scrollBehavior: const _NoStretchScrollBehavior(),
      home: home ?? const _AuthGate(),
    );
  }
}

/// Android 12+ stretches the page when you scroll past its end.
/// Here lists simply stop at the edge, with no stretch or glow.
class _NoStretchScrollBehavior extends MaterialScrollBehavior {
  const _NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const ClampingScrollPhysics();
}

/// Signed out -> login screen. Signed in -> home screen.
/// Switches by itself whenever the sign-in state changes.
class _AuthGate extends ConsumerWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(authStateProvider);
    return switch (uid) {
      AsyncData(value: null) || AsyncError() => const LoginScreen(),
      AsyncData() => const ProfileScreen(),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

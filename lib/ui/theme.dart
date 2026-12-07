import 'package:material_ui/material_ui.dart';

import 'widgets/starry_background.dart';

/// The app's look: deep purple night, silver and lilac accents.
/// Every screen takes its colours from here, so the palette can be
/// changed in one place.
abstract final class AppColors {
  static const night = Color(0xFF140B24); // page background
  static const plum = Color(0xFF22163A); // cards, dialogs
  static const plumHigh = Color(0xFF2E1F4C); // raised parts, inputs
  static const lilac = Color(0xFFC9B6F2); // main accent
  static const silver = Color(0xFFCFD2DC); // second accent, borders
  static const mist = Color(0xFFA9A2BD); // secondary text
  static const text = Color(0xFFEFEAF8); // main text
  static const rose = Color(0xFFF2A7B8); // errors, delete
}

/// Elegant old-book serif for headings and for the fortune-teller's
/// texts (Cormorant Garamond, SIL Open Font License, see assets/fonts/).
/// Buttons, fields and small labels keep the plain system font.
const displayFont = 'CormorantGaramond';

/// Style for the readings themselves: horoscope and tarot texts.
/// Cormorant has small lowercase letters, so it is set a little larger.
TextStyle readingStyle(BuildContext context) => Theme.of(context)
    .textTheme
    .bodyLarge!
    .copyWith(
      fontFamily: displayFont,
      fontSize: 19,
      fontWeight: FontWeight.w500,
      height: 1.5,
    );

TextTheme _textTheme(ColorScheme scheme) {
  final base = Typography.material2021(colorScheme: scheme).white
      .apply(bodyColor: AppColors.text, displayColor: AppColors.text);

  TextStyle? heading(TextStyle? style, double size) => style?.copyWith(
    fontFamily: displayFont,
    fontSize: size,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
    height: 1.2,
  );

  return base.copyWith(
    displayLarge: heading(base.displayLarge, 60),
    displayMedium: heading(base.displayMedium, 48),
    displaySmall: heading(base.displaySmall, 40),
    headlineLarge: heading(base.headlineLarge, 36),
    headlineMedium: heading(base.headlineMedium, 32),
    headlineSmall: heading(base.headlineSmall, 27),
    titleLarge: heading(base.titleLarge, 24),
    titleMedium: heading(base.titleMedium, 19),
    titleSmall: heading(base.titleSmall, 17),
  );
}

ThemeData buildAppTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF6B4FA0),
        brightness: Brightness.dark,
      ).copyWith(
        primary: AppColors.lilac,
        onPrimary: AppColors.night,
        secondary: AppColors.silver,
        onSecondary: AppColors.night,
        surface: AppColors.night,
        onSurface: AppColors.text,
        onSurfaceVariant: AppColors.mist,
        surfaceContainerLow: AppColors.plum,
        surfaceContainer: AppColors.plum,
        surfaceContainerHigh: AppColors.plumHigh,
        surfaceContainerHighest: AppColors.plumHigh,
        outline: AppColors.silver.withValues(alpha: 0.35),
        outlineVariant: AppColors.silver.withValues(alpha: 0.15),
        error: AppColors.rose,
      );

  final silverEdge = BorderSide(
    color: AppColors.silver.withValues(alpha: 0.18),
  );

  return ThemeData(
    colorScheme: scheme,
    textTheme: _textTheme(scheme),
    // Pages are see-through: the sky comes from StarryPageTransitionsBuilder,
    // which puts every page on a StarryBackground.
    scaffoldBackgroundColor: Colors.transparent,
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final platform in TargetPlatform.values)
          platform: const StarryPageTransitionsBuilder(),
      },
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      scrolledUnderElevation: 0,
      foregroundColor: AppColors.text,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: displayFont,
        color: AppColors.text,
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.plum,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: silverEdge,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.plum,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: silverEdge,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 16, letterSpacing: 0.8),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        side: BorderSide(color: AppColors.silver.withValues(alpha: 0.5)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.plumHigh,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.lilac),
      ),
    ),
    listTileTheme: const ListTileThemeData(iconColor: AppColors.silver),
    dividerTheme: DividerThemeData(
      color: AppColors.silver.withValues(alpha: 0.12),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.plumHigh,
      contentTextStyle: TextStyle(color: AppColors.text),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

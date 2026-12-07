// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MüneccimE';

  @override
  String get entertainmentDisclaimer => 'For entertainment purposes only.';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signUpTitle => 'Create account';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get birthDateLabel => 'Birth date';

  @override
  String get signInButton => 'Sign in';

  @override
  String get signUpButton => 'Sign up';

  @override
  String get goToSignUp => 'No account yet? Sign up';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get passwordResetSent =>
      'If this email is registered, a reset link has been sent.';

  @override
  String get signOut => 'Sign out';

  @override
  String helloUser(String name) {
    return 'Hello, $name';
  }

  @override
  String get errorNameRequired => 'Please enter your name.';

  @override
  String get errorEmailInvalid => 'Please enter a valid email.';

  @override
  String get errorPasswordShort => 'Password must be at least 6 characters.';

  @override
  String get errorPasswordMismatch => 'Passwords do not match.';

  @override
  String get errorBirthDateRequired => 'Please choose your birth date.';

  @override
  String get authErrorWrongCredentials => 'Email or password is incorrect.';

  @override
  String get authErrorEmailInUse => 'This email is already registered.';

  @override
  String get authErrorWeakPassword => 'This password is too weak.';

  @override
  String get authErrorNetwork => 'No connection. Please try again.';

  @override
  String get authErrorInvalidBirthDate =>
      'Birth date must be between 1900 and today.';

  @override
  String get authErrorUnknown => 'Something went wrong. Please try again.';

  @override
  String get signAries => 'Aries';

  @override
  String get signTaurus => 'Taurus';

  @override
  String get signGemini => 'Gemini';

  @override
  String get signCancer => 'Cancer';

  @override
  String get signLeo => 'Leo';

  @override
  String get signVirgo => 'Virgo';

  @override
  String get signLibra => 'Libra';

  @override
  String get signScorpio => 'Scorpio';

  @override
  String get signSagittarius => 'Sagittarius';

  @override
  String get signCapricorn => 'Capricorn';

  @override
  String get signAquarius => 'Aquarius';

  @override
  String get signPisces => 'Pisces';

  @override
  String get zodiacSignsButton => 'Zodiac signs';

  @override
  String get yourSign => 'Your sign';

  @override
  String get contentLoadError => 'Couldn\'t load the text. Please try again.';

  @override
  String get tarotTitle => 'Tarot';

  @override
  String get tarotHint => 'Think of a question, then draw.';

  @override
  String get drawCardsButton => 'Draw cards';

  @override
  String get oneCard => '1 card';

  @override
  String get threeCards => '3 cards';

  @override
  String get positionPast => 'Past';

  @override
  String get positionPresent => 'Present';

  @override
  String get positionFuture => 'Future';

  @override
  String get saveReading => 'Save';

  @override
  String get readingSaved => 'Saved';

  @override
  String get saveFailed => 'Could not save. Please try again.';

  @override
  String get savedReadingsTitle => 'Saved readings';

  @override
  String get noSavedReadings => 'No saved readings yet.';

  @override
  String get deleteReadingQuestion => 'Delete this reading?';

  @override
  String get deleteButton => 'Delete';

  @override
  String get deleteFailed => 'Could not delete. Please try again.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageSection => 'Language';

  @override
  String get deviceLanguage => 'Device language';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountWarning =>
      'This permanently deletes your profile, all saved readings and your account. It cannot be undone. Enter your password to confirm.';

  @override
  String get accountDeleted => 'Your account has been deleted.';

  @override
  String get todaysReading => 'Read today\'s reading';

  @override
  String get homeSignsHint => 'Daily readings for all 12 signs';

  @override
  String get homeTarotHint => 'One card, or past, present, future';

  @override
  String get tapToReveal => 'Tap to turn over';

  @override
  String get todaysMoon => 'Today\'s Moon';

  @override
  String get compatibilityTitle => 'Compatibility';

  @override
  String get homeCompatibilityHint => 'How well do two signs match?';

  @override
  String get coffeeTitle => 'Coffee Reading';

  @override
  String get homeCoffeeHint => 'What does your cup tell?';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get coffeeComingSoonText =>
      'Take a photo of your cup and let AI read your fortune. Drink your coffee, turn the cup upside down and let it cool; leave the rest to us.';

  @override
  String get coffeeComingSoonNote =>
      'We are working on this feature. Coming very soon!';

  @override
  String get chooseSign => 'Choose a sign';

  @override
  String get signProfileTitle => 'Sign Profile';

  @override
  String get todaysReadingTitle => 'Today\'s Reading';

  @override
  String get datesLabel => 'Dates';

  @override
  String get elementLabel => 'Element';

  @override
  String get planetLabel => 'Ruling planet';

  @override
  String get strengthsLabel => 'Strengths';

  @override
  String get weaknessesLabel => 'Weaknesses';

  @override
  String get luckyColorLabel => 'Lucky colour';

  @override
  String get luckyNumberLabel => 'Lucky number';

  @override
  String get luckyStoneLabel => 'Lucky stone';

  @override
  String get elementFire => 'Fire';

  @override
  String get elementEarth => 'Earth';

  @override
  String get elementAir => 'Air';

  @override
  String get elementWater => 'Water';

  @override
  String tarotLeftToday(int left, int limit) {
    return 'Readings left today: $left of $limit';
  }

  @override
  String get tarotLimitReached =>
      'The cards have spoken enough for today. We will be waiting for you tomorrow.';

  @override
  String tarotNextReadingIn(int hours, int minutes) {
    return 'New readings in $hours h $minutes min';
  }

  @override
  String get tarotUsageError =>
      'Could not check your readings. Please check your connection and try again.';
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// App name (same in every language).
  ///
  /// In en, this message translates to:
  /// **'MüneccimE'**
  String get appTitle;

  /// Shown under horoscope and tarot texts.
  ///
  /// In en, this message translates to:
  /// **'For entertainment purposes only.'**
  String get entertainmentDisclaimer;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUpTitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// No description provided for @birthDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Birth date'**
  String get birthDateLabel;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInButton;

  /// No description provided for @signUpButton.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUpButton;

  /// No description provided for @goToSignUp.
  ///
  /// In en, this message translates to:
  /// **'No account yet? Sign up'**
  String get goToSignUp;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @passwordResetSent.
  ///
  /// In en, this message translates to:
  /// **'If this email is registered, a reset link has been sent.'**
  String get passwordResetSent;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @helloUser.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String helloUser(String name);

  /// No description provided for @errorNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name.'**
  String get errorNameRequired;

  /// No description provided for @errorEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email.'**
  String get errorEmailInvalid;

  /// No description provided for @errorPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get errorPasswordShort;

  /// No description provided for @errorPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get errorPasswordMismatch;

  /// No description provided for @errorBirthDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Please choose your birth date.'**
  String get errorBirthDateRequired;

  /// No description provided for @authErrorWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get authErrorWrongCredentials;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered.'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'This password is too weak.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Please try again.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorInvalidBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Birth date must be between 1900 and today.'**
  String get authErrorInvalidBirthDate;

  /// No description provided for @authErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authErrorUnknown;

  /// No description provided for @signAries.
  ///
  /// In en, this message translates to:
  /// **'Aries'**
  String get signAries;

  /// No description provided for @signTaurus.
  ///
  /// In en, this message translates to:
  /// **'Taurus'**
  String get signTaurus;

  /// No description provided for @signGemini.
  ///
  /// In en, this message translates to:
  /// **'Gemini'**
  String get signGemini;

  /// No description provided for @signCancer.
  ///
  /// In en, this message translates to:
  /// **'Cancer'**
  String get signCancer;

  /// No description provided for @signLeo.
  ///
  /// In en, this message translates to:
  /// **'Leo'**
  String get signLeo;

  /// No description provided for @signVirgo.
  ///
  /// In en, this message translates to:
  /// **'Virgo'**
  String get signVirgo;

  /// No description provided for @signLibra.
  ///
  /// In en, this message translates to:
  /// **'Libra'**
  String get signLibra;

  /// No description provided for @signScorpio.
  ///
  /// In en, this message translates to:
  /// **'Scorpio'**
  String get signScorpio;

  /// No description provided for @signSagittarius.
  ///
  /// In en, this message translates to:
  /// **'Sagittarius'**
  String get signSagittarius;

  /// No description provided for @signCapricorn.
  ///
  /// In en, this message translates to:
  /// **'Capricorn'**
  String get signCapricorn;

  /// No description provided for @signAquarius.
  ///
  /// In en, this message translates to:
  /// **'Aquarius'**
  String get signAquarius;

  /// No description provided for @signPisces.
  ///
  /// In en, this message translates to:
  /// **'Pisces'**
  String get signPisces;

  /// No description provided for @zodiacSignsButton.
  ///
  /// In en, this message translates to:
  /// **'Zodiac signs'**
  String get zodiacSignsButton;

  /// No description provided for @yourSign.
  ///
  /// In en, this message translates to:
  /// **'Your sign'**
  String get yourSign;

  /// No description provided for @contentLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the text. Please try again.'**
  String get contentLoadError;

  /// No description provided for @tarotTitle.
  ///
  /// In en, this message translates to:
  /// **'Tarot'**
  String get tarotTitle;

  /// No description provided for @tarotHint.
  ///
  /// In en, this message translates to:
  /// **'Think of a question, then draw.'**
  String get tarotHint;

  /// No description provided for @drawCardsButton.
  ///
  /// In en, this message translates to:
  /// **'Draw cards'**
  String get drawCardsButton;

  /// No description provided for @oneCard.
  ///
  /// In en, this message translates to:
  /// **'1 card'**
  String get oneCard;

  /// No description provided for @threeCards.
  ///
  /// In en, this message translates to:
  /// **'3 cards'**
  String get threeCards;

  /// No description provided for @positionPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get positionPast;

  /// No description provided for @positionPresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get positionPresent;

  /// No description provided for @positionFuture.
  ///
  /// In en, this message translates to:
  /// **'Future'**
  String get positionFuture;

  /// No description provided for @saveReading.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveReading;

  /// No description provided for @readingSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get readingSaved;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Please try again.'**
  String get saveFailed;

  /// No description provided for @savedReadingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved readings'**
  String get savedReadingsTitle;

  /// No description provided for @noSavedReadings.
  ///
  /// In en, this message translates to:
  /// **'No saved readings yet.'**
  String get noSavedReadings;

  /// No description provided for @deleteReadingQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this reading?'**
  String get deleteReadingQuestion;

  /// No description provided for @deleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteButton;

  /// No description provided for @deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete. Please try again.'**
  String get deleteFailed;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @languageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSection;

  /// No description provided for @deviceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get deviceLanguage;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your profile, all saved readings and your account. It cannot be undone. Enter your password to confirm.'**
  String get deleteAccountWarning;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get accountDeleted;

  /// No description provided for @todaysReading.
  ///
  /// In en, this message translates to:
  /// **'Read today\'s reading'**
  String get todaysReading;

  /// No description provided for @homeSignsHint.
  ///
  /// In en, this message translates to:
  /// **'Daily readings for all 12 signs'**
  String get homeSignsHint;

  /// No description provided for @homeTarotHint.
  ///
  /// In en, this message translates to:
  /// **'One card, or past, present, future'**
  String get homeTarotHint;

  /// No description provided for @tapToReveal.
  ///
  /// In en, this message translates to:
  /// **'Tap to turn over'**
  String get tapToReveal;

  /// No description provided for @todaysMoon.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Moon'**
  String get todaysMoon;

  /// No description provided for @compatibilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Compatibility'**
  String get compatibilityTitle;

  /// No description provided for @homeCompatibilityHint.
  ///
  /// In en, this message translates to:
  /// **'How well do two signs match?'**
  String get homeCompatibilityHint;

  /// No description provided for @coffeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Coffee Reading'**
  String get coffeeTitle;

  /// No description provided for @homeCoffeeHint.
  ///
  /// In en, this message translates to:
  /// **'What does your cup tell?'**
  String get homeCoffeeHint;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @coffeeComingSoonText.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of your cup and let AI read your fortune. Drink your coffee, turn the cup upside down and let it cool; leave the rest to us.'**
  String get coffeeComingSoonText;

  /// No description provided for @coffeeComingSoonNote.
  ///
  /// In en, this message translates to:
  /// **'We are working on this feature. Coming very soon!'**
  String get coffeeComingSoonNote;

  /// No description provided for @chooseSign.
  ///
  /// In en, this message translates to:
  /// **'Choose a sign'**
  String get chooseSign;

  /// No description provided for @signProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign Profile'**
  String get signProfileTitle;

  /// No description provided for @todaysReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Reading'**
  String get todaysReadingTitle;

  /// No description provided for @datesLabel.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get datesLabel;

  /// No description provided for @elementLabel.
  ///
  /// In en, this message translates to:
  /// **'Element'**
  String get elementLabel;

  /// No description provided for @planetLabel.
  ///
  /// In en, this message translates to:
  /// **'Ruling planet'**
  String get planetLabel;

  /// No description provided for @strengthsLabel.
  ///
  /// In en, this message translates to:
  /// **'Strengths'**
  String get strengthsLabel;

  /// No description provided for @weaknessesLabel.
  ///
  /// In en, this message translates to:
  /// **'Weaknesses'**
  String get weaknessesLabel;

  /// No description provided for @luckyColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Lucky colour'**
  String get luckyColorLabel;

  /// No description provided for @luckyNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Lucky number'**
  String get luckyNumberLabel;

  /// No description provided for @luckyStoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Lucky stone'**
  String get luckyStoneLabel;

  /// No description provided for @elementFire.
  ///
  /// In en, this message translates to:
  /// **'Fire'**
  String get elementFire;

  /// No description provided for @elementEarth.
  ///
  /// In en, this message translates to:
  /// **'Earth'**
  String get elementEarth;

  /// No description provided for @elementAir.
  ///
  /// In en, this message translates to:
  /// **'Air'**
  String get elementAir;

  /// No description provided for @elementWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get elementWater;

  /// No description provided for @tarotLeftToday.
  ///
  /// In en, this message translates to:
  /// **'Readings left today: {left} of {limit}'**
  String tarotLeftToday(int left, int limit);

  /// No description provided for @tarotLimitReached.
  ///
  /// In en, this message translates to:
  /// **'The cards have spoken enough for today. We will be waiting for you tomorrow.'**
  String get tarotLimitReached;

  /// No description provided for @tarotNextReadingIn.
  ///
  /// In en, this message translates to:
  /// **'New readings in {hours} h {minutes} min'**
  String tarotNextReadingIn(int hours, int minutes);

  /// No description provided for @tarotUsageError.
  ///
  /// In en, this message translates to:
  /// **'Could not check your readings. Please check your connection and try again.'**
  String get tarotUsageError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'MüneccimE';

  @override
  String get entertainmentDisclaimer => 'Eğlence amaçlıdır.';

  @override
  String get signInTitle => 'Giriş yap';

  @override
  String get signUpTitle => 'Hesap oluştur';

  @override
  String get fullNameLabel => 'Ad soyad';

  @override
  String get emailLabel => 'E-posta';

  @override
  String get passwordLabel => 'Şifre';

  @override
  String get confirmPasswordLabel => 'Şifreyi onayla';

  @override
  String get birthDateLabel => 'Doğum tarihi';

  @override
  String get signInButton => 'Giriş yap';

  @override
  String get signUpButton => 'Kayıt ol';

  @override
  String get goToSignUp => 'Hesabınız yok mu? Kayıt olun';

  @override
  String get forgotPassword => 'Şifremi unuttum';

  @override
  String get passwordResetSent =>
      'Bu e-posta kayıtlıysa sıfırlama bağlantısı gönderildi.';

  @override
  String get signOut => 'Çıkış yap';

  @override
  String helloUser(String name) {
    return 'Merhaba, $name';
  }

  @override
  String get errorNameRequired => 'Lütfen adınızı girin.';

  @override
  String get errorEmailInvalid => 'Lütfen geçerli bir e-posta girin.';

  @override
  String get errorPasswordShort => 'Şifre en az 6 karakter olmalı.';

  @override
  String get errorPasswordMismatch => 'Şifreler eşleşmiyor.';

  @override
  String get errorBirthDateRequired => 'Lütfen doğum tarihinizi seçin.';

  @override
  String get authErrorWrongCredentials => 'E-posta ya da şifre hatalı.';

  @override
  String get authErrorEmailInUse => 'Bu e-posta zaten kayıtlı.';

  @override
  String get authErrorWeakPassword => 'Bu şifre çok zayıf.';

  @override
  String get authErrorNetwork => 'Bağlantı yok. Lütfen tekrar deneyin.';

  @override
  String get authErrorInvalidBirthDate =>
      'Doğum tarihi 1900 ile bugün arasında olmalı.';

  @override
  String get authErrorUnknown =>
      'Bir şeyler ters gitti. Lütfen tekrar deneyin.';

  @override
  String get signAries => 'Koç';

  @override
  String get signTaurus => 'Boğa';

  @override
  String get signGemini => 'İkizler';

  @override
  String get signCancer => 'Yengeç';

  @override
  String get signLeo => 'Aslan';

  @override
  String get signVirgo => 'Başak';

  @override
  String get signLibra => 'Terazi';

  @override
  String get signScorpio => 'Akrep';

  @override
  String get signSagittarius => 'Yay';

  @override
  String get signCapricorn => 'Oğlak';

  @override
  String get signAquarius => 'Kova';

  @override
  String get signPisces => 'Balık';

  @override
  String get zodiacSignsButton => 'Burçlar';

  @override
  String get yourSign => 'Burcunuz';

  @override
  String get contentLoadError => 'Metin yüklenemedi. Lütfen tekrar deneyin.';

  @override
  String get tarotTitle => 'Tarot';

  @override
  String get tarotHint => 'Aklınızdan bir soru geçirin, sonra kartları çekin.';

  @override
  String get drawCardsButton => 'Kartları çekin';

  @override
  String get oneCard => '1 kart';

  @override
  String get threeCards => '3 kart';

  @override
  String get positionPast => 'Geçmiş';

  @override
  String get positionPresent => 'Şimdi';

  @override
  String get positionFuture => 'Gelecek';

  @override
  String get saveReading => 'Kaydet';

  @override
  String get readingSaved => 'Kaydedildi';

  @override
  String get saveFailed => 'Kaydedilemedi. Lütfen tekrar deneyin.';

  @override
  String get savedReadingsTitle => 'Kayıtlı okumalar';

  @override
  String get noSavedReadings => 'Henüz kayıtlı okuma yok.';

  @override
  String get deleteReadingQuestion => 'Bu okuma silinsin mi?';

  @override
  String get deleteButton => 'Sil';

  @override
  String get deleteFailed => 'Silinemedi. Lütfen tekrar deneyin.';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get languageSection => 'Dil';

  @override
  String get deviceLanguage => 'Cihaz dili';

  @override
  String get privacyPolicy => 'Gizlilik politikası';

  @override
  String get deleteAccount => 'Hesabı sil';

  @override
  String get deleteAccountWarning =>
      'Bu işlem profilinizi, kayıtlı tüm okumalarınızı ve hesabınızı kalıcı olarak siler. Geri alınamaz. Onaylamak için şifrenizi girin.';

  @override
  String get accountDeleted => 'Hesabınız silindi.';

  @override
  String get todaysReading => 'Günün yorumunu okuyun';

  @override
  String get homeSignsHint => '12 burcun günlük yorumu';

  @override
  String get homeTarotHint => 'Tek kart ya da geçmiş, şimdi, gelecek';

  @override
  String get tapToReveal => 'Çevirmek için dokunun';

  @override
  String get todaysMoon => 'Bugünün Ay\'ı';

  @override
  String get compatibilityTitle => 'Burç Uyumu';

  @override
  String get homeCompatibilityHint => 'İki burç ne kadar uyumlu?';

  @override
  String get coffeeTitle => 'Kahve Falı';

  @override
  String get homeCoffeeHint => 'Fincanınız neler anlatıyor?';

  @override
  String get comingSoon => 'Yakında';

  @override
  String get coffeeComingSoonText =>
      'Fincanınızın fotoğrafını çekin, falınızı yapay zekâ yorumlasın. Kahvenizi için, fincanı ters kapatıp soğumasını bekleyin; gerisini bize bırakın.';

  @override
  String get coffeeComingSoonNote =>
      'Bu özellik üzerinde çalışıyoruz. Çok yakında burada!';

  @override
  String get chooseSign => 'Burç seçin';

  @override
  String get signProfileTitle => 'Burç Profili';

  @override
  String get todaysReadingTitle => 'Günün Yorumu';

  @override
  String get datesLabel => 'Tarihler';

  @override
  String get elementLabel => 'Element';

  @override
  String get planetLabel => 'Yönetici gezegen';

  @override
  String get strengthsLabel => 'Güçlü yanlar';

  @override
  String get weaknessesLabel => 'Zayıf yanlar';

  @override
  String get luckyColorLabel => 'Şanslı renk';

  @override
  String get luckyNumberLabel => 'Şanslı sayı';

  @override
  String get luckyStoneLabel => 'Şanslı taş';

  @override
  String get elementFire => 'Ateş';

  @override
  String get elementEarth => 'Toprak';

  @override
  String get elementAir => 'Hava';

  @override
  String get elementWater => 'Su';

  @override
  String tarotLeftToday(int left, int limit) {
    return 'Bugün kalan fal hakkınız: $left / $limit';
  }

  @override
  String get tarotLimitReached =>
      'Kartlar bugün size yeterince konuştu. Yarın yeniden bekleriz.';

  @override
  String tarotNextReadingIn(int hours, int minutes) {
    return 'Yeni fal hakkınız $hours saat $minutes dakika sonra';
  }

  @override
  String get tarotUsageError =>
      'Fal hakkınız kontrol edilemedi. Bağlantınızı kontrol edip tekrar deneyin.';
}

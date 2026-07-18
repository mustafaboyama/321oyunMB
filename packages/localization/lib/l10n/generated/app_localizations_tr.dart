// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => '3 2 1!';

  @override
  String get commonRetry => 'Tekrar dene';

  @override
  String get commonCancel => 'Vazgeç';

  @override
  String get commonOk => 'Tamam';

  @override
  String get commonSave => 'Kaydet';

  @override
  String get commonSkip => 'Atla';

  @override
  String get commonNext => 'İleri';

  @override
  String get commonBack => 'Geri';

  @override
  String get commonContinue => 'Devam et';

  @override
  String get commonLoading => 'Yükleniyor…';

  @override
  String get commonComingSoon => 'Yakında';

  @override
  String get commonPreview => 'Önizleme';

  @override
  String get commonRemove => 'Kaldır';

  @override
  String get commonChange => 'Değiştir';

  @override
  String get commonDone => 'Bitti';

  @override
  String get errorNetwork =>
      'Ağa ulaşılamadı. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get errorOffline =>
      'Çevrimdışısınız. Bazı özellikler şu anda kullanılamıyor.';

  @override
  String get errorAuth =>
      'Giriş yapılamadı. Bilgilerinizi kontrol edip tekrar deneyin.';

  @override
  String get errorValidation => 'Lütfen işaretlenen alanları kontrol edin.';

  @override
  String get errorAuthorization => 'Bunu yapma yetkiniz yok.';

  @override
  String get errorNotFound => 'Aradığınızı bulamadık.';

  @override
  String get errorConflict => 'Bu zaten kullanılıyor. Başka bir şey deneyin.';

  @override
  String get errorRateLimit =>
      'Bunu çok hızlı yapıyorsunuz. Lütfen biraz bekleyin.';

  @override
  String get errorServer =>
      'Bizim tarafımızda bir sorun oluştu. Lütfen tekrar deneyin.';

  @override
  String get errorUnknown =>
      'Beklenmeyen bir hata oluştu. Lütfen tekrar deneyin.';

  @override
  String get languagePopupTitle => 'Dilini seç';

  @override
  String get languagePopupSubtitle =>
      'Bunu istediğin zaman Ayarlar\'dan değiştirebilirsin.';

  @override
  String get languagePopupConfirm => 'Devam et';

  @override
  String get welcomeTitle => 'Futbol bilgisi, üç turda bir';

  @override
  String get welcomeSubtitle =>
      'Hızlı ve keskin mini oyunlarla futbol bilgini test et.';

  @override
  String get welcomeContinueAsGuest => 'Misafir olarak devam et';

  @override
  String get welcomeSignIn => 'Giriş yap';

  @override
  String get welcomeRegister => 'Hesap oluştur';

  @override
  String get authGateTitle => 'Devam etmek için hesap oluştur';

  @override
  String get authGateBody =>
      'Misafir olarak gezinme ilerlemeni kaydetmez ve çevrimiçi oynamayı açmaz. İstatistiklerini korumak ve çevrimiçi oynamak için kayıt ol.';

  @override
  String get authGateRegister => 'Kayıt ol';

  @override
  String get authGateSignIn => 'Giriş yap';

  @override
  String get authGateCancel => 'Şimdi değil';

  @override
  String get authIdentifierLabel => 'E-posta veya kullanıcı adı';

  @override
  String get authPasswordLabel => 'Şifre';

  @override
  String get authSignInSubmit => 'Giriş yap';

  @override
  String get authSignInWithGoogle => 'Google ile devam et';

  @override
  String get authSignInWithApple => 'Apple ile devam et';

  @override
  String get authForgotPassword => 'Şifreni mi unuttun?';

  @override
  String get authResetPasswordSent =>
      'Bu e-posta kayıtlıysa bir sıfırlama bağlantısı gönderdik.';

  @override
  String get registerTitle => 'Hesabını oluştur';

  @override
  String get registerEmailLabel => 'E-posta';

  @override
  String get registerPasswordLabel => 'Şifre';

  @override
  String get registerPasswordConfirmLabel => 'Şifreyi onayla';

  @override
  String get registerUsernameLabel => 'Kullanıcı adı';

  @override
  String get registerUsernameHelper =>
      '3-20 karakter: harf, rakam, nokta, alt çizgi.';

  @override
  String get registerDisplayNameLabel => 'Görünen ad';

  @override
  String get registerDateOfBirthLabel => 'Doğum tarihi';

  @override
  String get registerCountryLabel => 'Ülke';

  @override
  String get registerTermsLabel => 'Kullanım Koşulları\'nı kabul ediyorum';

  @override
  String get registerPrivacyLabel => 'Gizlilik Politikası\'nı onaylıyorum';

  @override
  String get registerMarketingTitle => 'Pazarlama iletişimleri';

  @override
  String get registerMarketingAllow => 'Pazarlama iletişimlerine izin ver';

  @override
  String get registerMarketingDeny => 'Pazarlama iletişimlerine izin verme';

  @override
  String get registerSubmit => 'Hesap oluştur';

  @override
  String get registerCompleteProfileTitle => 'Hesabını tamamla';

  @override
  String get registerCompleteProfileBody =>
      'Devam etmeden önce birkaç bilgiye daha ihtiyacımız var.';

  @override
  String get validationEmailInvalid => 'Geçerli bir e-posta adresi girin.';

  @override
  String get validationPasswordTooShort => 'Şifre en az 8 karakter olmalı.';

  @override
  String get validationPasswordsDontMatch => 'Şifreler eşleşmiyor.';

  @override
  String get validationUsernameLength => 'Kullanıcı adı 3-20 karakter olmalı.';

  @override
  String get validationUsernameCharacters =>
      'Yalnızca harf, rakam, nokta ve alt çizgiye izin verilir.';

  @override
  String get validationUsernameEdgePeriod =>
      'Kullanıcı adı nokta ile başlayamaz veya bitemez.';

  @override
  String get validationUsernameConsecutivePeriods =>
      'Kullanıcı adında art arda nokta olamaz.';

  @override
  String get validationUsernameTaken => 'Bu kullanıcı adı zaten alınmış.';

  @override
  String get validationUsernameReserved => 'Bu kullanıcı adı kullanılamaz.';

  @override
  String get validationDisplayNameRequired => 'Bir görünen ad girin.';

  @override
  String get validationDateOfBirthFuture => 'Doğum tarihi gelecekte olamaz.';

  @override
  String get validationDateOfBirthInvalid => 'Geçerli bir doğum tarihi girin.';

  @override
  String get validationTermsRequired =>
      'Kullanım Koşulları\'nı kabul etmelisiniz.';

  @override
  String get validationPrivacyRequired =>
      'Gizlilik Politikası\'nı onaylamalısınız.';

  @override
  String get validationMarketingRequired =>
      'Bir pazarlama iletişimi tercihi seçin.';

  @override
  String get validationRequired => 'Bu alan zorunludur.';

  @override
  String get verificationReminderTitle => 'E-postanı doğrula';

  @override
  String get verificationReminderBody =>
      'E-posta adresine bir doğrulama bağlantısı gönderdik.';

  @override
  String get verificationReminderResend => 'E-postayı tekrar gönder';

  @override
  String get verificationReminderDismiss => 'Kapat';

  @override
  String get verificationStatusVerified => 'Doğrulandı';

  @override
  String get verificationStatusUnverified => 'Doğrulanmadı';

  @override
  String get favoriteTeamTitle => 'Favori bir takım seç';

  @override
  String get favoriteTeamSubtitle =>
      'İsteğe bağlı — profilinden istediğin zaman değiştirebilirsin.';

  @override
  String get favoriteTeamSearchHint => 'Takım ara';

  @override
  String get favoriteTeamSkip => 'Şimdilik atla';

  @override
  String get favoriteTeamNone => 'Favori takım yok';

  @override
  String get interestsTitle => 'Neyle ilgileniyorsun?';

  @override
  String get interestsSubtitle => 'İsteğe bağlı — istediğin kadar seç.';

  @override
  String get interestsSkip => 'Şimdilik atla';

  @override
  String tutorialProgress(int step, int total) {
    return '$step / $total';
  }

  @override
  String get tutorialSkip => 'Eğitimi atla';

  @override
  String get tutorialStep1Title => 'Kataloğa hoş geldin';

  @override
  String get tutorialStep1Body =>
      'Burası ana ekranın — tüm oyun modları burada.';

  @override
  String get tutorialStep2Title => 'Bir oyun seç';

  @override
  String get tutorialStep2Body =>
      'Oynamadan önce ne olduğunu görmek için herhangi bir oyun kartına dokun.';

  @override
  String get tutorialStep3Title => 'Tek başına oyna';

  @override
  String get tutorialStep3Body =>
      'Tek oyunculu oyunlar hızlı turlardır — sonuçlarını kaydetmek için giriş yap.';

  @override
  String get tutorialStep4Title => 'Çevrimiçi meydan okumalar';

  @override
  String get tutorialStep4Body =>
      '1v1 ve oda maçları yakında geliyor — bu, önümüzdekilerin bir önizlemesi.';

  @override
  String get tutorialStep5Title => 'Profilin';

  @override
  String get tutorialStep5Body =>
      'Herkese açık Oyuncu ID\'n burada — arkadaşlarınla kullanıcı adın yerine bunu paylaş.';

  @override
  String get tutorialStep6Title => 'Arkadaşlar';

  @override
  String get tutorialStep6Body =>
      'Sosyal özellikler açıldığında kullanıcı adı veya Oyuncu ID ile arkadaş ekle.';

  @override
  String get tutorialStep7Title => 'Liderlik tabloları';

  @override
  String get tutorialStep7Body =>
      'Puanını arkadaşlarınla, ülkenle ve dünyayla karşılaştır.';

  @override
  String get tutorialStep8Title => 'Başarılar ve rozetler';

  @override
  String get tutorialStep8Body =>
      'Oynadıkça rozetler kazan ve favorilerini sergile.';

  @override
  String get tutorialStep9Title => 'Bildirimler';

  @override
  String get tutorialStep9Body => 'Duyurular ve mesajlar burada görünecek.';

  @override
  String get tutorialStep10Title => 'Ayarlar';

  @override
  String get tutorialStep10Body =>
      'Dilini değiştir, bu eğitimi tekrar izle veya hesabını istediğin zaman yönet.';

  @override
  String get tutorialReplay => 'Eğitimi tekrar izle';

  @override
  String get navHome => 'Ana Sayfa';

  @override
  String get navGames => 'Oyunlar';

  @override
  String get navOnline => 'Çevrimiçi';

  @override
  String get navLeaderboard => 'Liderlik';

  @override
  String get navProfile => 'Profil';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String homeWelcomeTitle(String name) {
    return 'Tekrar hoş geldin, $name';
  }

  @override
  String get homeWelcomeGuestTitle => 'Hoş geldin';

  @override
  String get homeContinuePlaying => 'Oynamaya devam et';

  @override
  String get homeFeaturedGame => 'Öne çıkan oyun';

  @override
  String get homeSinglePlayerGames => 'Tek oyunculu oyunlar';

  @override
  String get homeOnlineChallenges => 'Çevrimiçi meydan okumalar';

  @override
  String get homeDailyChallenge => 'Günlük meydan okuma';

  @override
  String get homeTournamentPreview => 'Turnuvalar';

  @override
  String get homeFriendsActivity => 'Arkadaş etkinliği';

  @override
  String get homeLeaderboardPreview => 'Liderlik tablosu';

  @override
  String get homeAnnouncements => 'Haberler ve duyurular';

  @override
  String get homeGuestCta =>
      'İlerlemeni kaydetmek ve çevrimiçi oynamak için bir hesap oluştur.';

  @override
  String get gameCatalogTitle => 'Oyunlar';

  @override
  String get gameStatusPlayable => 'Şimdi oyna';

  @override
  String get gameStatusPreview => 'Önizleme';

  @override
  String get gameTransferDetectiveTitle => 'Transfer Dedektifi';

  @override
  String get gameTransferDetectiveDescription =>
      'Bir oyuncunun kariyer takımlarını kronolojik sıraya koy.';

  @override
  String get gameOneClubPlayersTitle => 'Tek Kulüp Oyuncuları';

  @override
  String get gameOneClubPlayersDescription =>
      'Süre bitmeden hızlı evet/hayır kararları ver.';

  @override
  String oneClubPromptEntireCareer(String name) {
    return '$name tüm kariyerini tek bir kulüpte mi geçirdi?';
  }

  @override
  String oneClubPromptMoreThanTenYears(String name) {
    return '$name on yıldan fazla profesyonel oynadı mı?';
  }

  @override
  String get commonYes => 'Evet';

  @override
  String get commonNo => 'Hayır';

  @override
  String get gameCareerBreakpointTitle => 'Kariyer Kırılma Noktası';

  @override
  String get gameCareerBreakpointDescription =>
      'Bir oyuncunun kariyer istatistiklerini olabildiğince yakın tahmin et.';

  @override
  String careerBreakpointPrompt(String statLabel, String name) {
    return '$name kaç kariyer $statLabel yaptı?';
  }

  @override
  String get careerBreakpointStatAppearances => 'maç';

  @override
  String get careerBreakpointStatGoals => 'gol';

  @override
  String get careerBreakpointStatAssists => 'asist';

  @override
  String get careerBreakpointGuessLabel => 'Tahminin';

  @override
  String get careerBreakpointSubmit => 'Tahmini gönder';

  @override
  String careerBreakpointCorrectValue(int value) {
    return 'Doğru cevap: $value';
  }

  @override
  String get gameCareerRouteTitle => 'Transfer Zinciri';

  @override
  String get gameCareerRouteDescription =>
      'İki oyuncuyu takım geçmişleri üzerinden birbirine bağla.';

  @override
  String get gameKnowTheValueTitle => 'Değeri Bil';

  @override
  String get gameKnowTheValueDescription =>
      'Bir oyuncunun geçmiş piyasa değerini tahmin et.';

  @override
  String get gameMarketTurbulenceTitle => 'Piyasa Dalgalanması';

  @override
  String get gameMarketTurbulenceDescription =>
      'Bir oyuncunun değerinin artıp artmadığını tahmin et.';

  @override
  String get gameFormationMasterTitle => 'Dizilim Ustası';

  @override
  String get gameFormationMasterDescription =>
      'Ünlü bir kadroda eksik oyuncuları tamamla.';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profilePlayerId => 'Oyuncu ID';

  @override
  String get profileEditDisplayName => 'Görünen adı düzenle';

  @override
  String get profileFavoriteTeam => 'Favori takım';

  @override
  String get profileCountry => 'Ülke';

  @override
  String get profileLanguage => 'Dil';

  @override
  String profileMemberSince(String date) {
    return '$date tarihinden beri üye';
  }

  @override
  String get profileStatsMatches => 'Maçlar';

  @override
  String get profileStatsWins => 'Galibiyet';

  @override
  String get profileStatsLosses => 'Mağlubiyet';

  @override
  String get profileStatsDraws => 'Beraberlik';

  @override
  String get profileStatsWinRate => 'Galibiyet oranı';

  @override
  String get profileStatsRating => 'Puan';

  @override
  String get profileBadgesTitle => 'Rozetler';

  @override
  String get profileMatchHistoryTitle => 'Maç geçmişi';

  @override
  String get profileFriendsTitle => 'Arkadaşlar';

  @override
  String get profileClanTitle => 'Klan';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsReplayTutorial => 'Eğitimi tekrar izle';

  @override
  String get settingsAccount => 'Hesap';

  @override
  String get settingsSignOut => 'Çıkış yap';

  @override
  String get settingsPrivacyPolicy => 'Gizlilik politikası';

  @override
  String get settingsTermsOfService => 'Kullanım koşulları';

  @override
  String get guestModeLabel => 'Misafir';
}

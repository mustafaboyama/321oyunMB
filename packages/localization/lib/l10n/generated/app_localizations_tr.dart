// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Üçikibir!';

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
  String get commonShowPassword => 'Şifreyi göster';

  @override
  String get commonHidePassword => 'Şifreyi gizle';

  @override
  String get languageSelectorSemanticLabel => 'Dili değiştir';

  @override
  String get welcomeTitle => 'Futbol bilgini oyuna çevir.';

  @override
  String get welcomeSubtitle =>
      'Arkadaşlarınla yarış, günlük oyunları tamamla ve sıralamada yüksel.';

  @override
  String get welcomeContinueAsGuest => 'Misafir olarak devam et';

  @override
  String get welcomeSignIn => 'Giriş yap';

  @override
  String get welcomeRegister => 'Hesap oluştur';

  @override
  String get welcomeShowcaseGameOneName => 'Takım Kesişimi';

  @override
  String get welcomeShowcaseGameTwoName => 'Kariyer Sırası';

  @override
  String get welcomeShowcaseGameThreeName => 'Kim Bu Futbolcu?';

  @override
  String get welcomeShowcaseTimeValue => '60 sn';

  @override
  String welcomeShowcaseRecordLabel(int value) {
    return 'Rekor $value';
  }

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
  String get authRememberMe => 'Beni hatırla';

  @override
  String get authBiometricSignIn => 'Biyometrik ile giriş yap';

  @override
  String get authBiometricEnablePromptTitle =>
      'Hızlı giriş etkinleştirilsin mi?';

  @override
  String get authBiometricEnablePromptBody =>
      'Bir sonraki girişte şifreni yazmadan Face ID, Touch ID veya parmak izinle giriş yapabilirsin.';

  @override
  String get authBiometricEnableConfirm => 'Etkinleştir';

  @override
  String get authBiometricEnableDecline => 'Şimdi değil';

  @override
  String get authGoogleLogoSemanticLabel => 'Google logosu';

  @override
  String get authAppleLogoSemanticLabel => 'Apple logosu';

  @override
  String get errorConfiguration =>
      'Bu giriş yöntemi şu anda kullanılamıyor. Lütfen başka bir seçenek deneyin.';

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
  String get registerUsernameChecking => 'Kontrol ediliyor…';

  @override
  String get registerUsernameAvailable => 'Bu kullanıcı adı uygun.';

  @override
  String get registerDisplayNameLabel => 'Takma ad';

  @override
  String get registerCountryLabel => 'Ülke';

  @override
  String get registerCountrySearchHint => 'Ülke ara';

  @override
  String get registerTermsPrefix => '';

  @override
  String get registerTermsLinkText => 'Kullanım Koşulları';

  @override
  String get registerTermsSuffix => '\'nı kabul ediyorum';

  @override
  String get registerPrivacyPrefix => '';

  @override
  String get registerPrivacyLinkText => 'Gizlilik Politikası';

  @override
  String get registerPrivacySuffix => '\'nı onaylıyorum';

  @override
  String get legalPlaceholderBody => 'Bu alan daha sonra güncellenecektir.';

  @override
  String get registerMarketingTitle => 'Pazarlama iletişimleri';

  @override
  String get registerMarketingOptionalLabel => 'İsteğe bağlı';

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
  String get validationUsernameTaken => 'Bu kullanıcı adı zaten kullanılıyor.';

  @override
  String get validationEmailTaken =>
      'Bu e-posta adresiyle daha önce hesap oluşturulmuş.';

  @override
  String get validationUsernameReserved => 'Bu kullanıcı adı kullanılamaz.';

  @override
  String get validationDisplayNameRequired => 'Bir takma ad girin.';

  @override
  String get validationTermsRequired =>
      'Kullanım Koşulları\'nı kabul etmelisiniz.';

  @override
  String get validationPrivacyRequired =>
      'Gizlilik Politikası\'nı onaylamalısınız.';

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
  String get verificationReminderSent => 'Doğrulama e-postası gönderildi';

  @override
  String get verificationReminderDismiss => 'Kapat';

  @override
  String get verificationStatusVerified => 'Doğrulandı';

  @override
  String get verificationStatusUnverified => 'Doğrulanmadı';

  @override
  String emailVerificationRewardBody(int count) {
    return 'E-postanı doğrula, +$count ekstra bilet kazan';
  }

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
  String get tutorialStep1Title => 'Ana ekranına hoş geldin';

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
  String get navTournament => 'Turnuva';

  @override
  String get navGames => 'Oyunlar';

  @override
  String get navMarket => 'Market';

  @override
  String get navOnline => 'Çevrimiçi';

  @override
  String get navLeaderboard => 'Liderlik';

  @override
  String get navProfile => 'Profil';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get homePlayNowButton => 'Hemen Oyna';

  @override
  String get homeDailyGameLabel => 'Günün Oyunu';

  @override
  String get homeDailyGameEmptyTitle => 'Uygun oyun yok';

  @override
  String get homeDailyGameEmptyBody =>
      'Bugün öne çıkarılacak aktif bir oyun yok — daha sonra tekrar kontrol et.';

  @override
  String get homeGuestLabel => 'Misafir';

  @override
  String get homeInsufficientEnergyTitle => 'Yeterli enerjin yok';

  @override
  String homeInsufficientEnergyBody(int required, int available) {
    return '$required enerji gerekiyor ama $available enerjin var.';
  }

  @override
  String homeInsufficientEnergyWatchAd(int amount) {
    return 'Reklam izle, +$amount enerji kazan';
  }

  @override
  String get homeInsufficientEnergyGoToMarket => 'Market\'e git';

  @override
  String homeEnergyNextIn(String time) {
    return 'Sonraki: $time';
  }

  @override
  String homeEnergyFullIn(String time) {
    return 'Tam dolum: $time';
  }

  @override
  String get homeEnergyFullLabel => 'Dolu';

  @override
  String get homeModeUnranked => 'Derecesiz';

  @override
  String get homeModeRanked => 'Dereceli';

  @override
  String get marketTicketsSectionTitle => 'Biletler';

  @override
  String get marketFreeTickets => 'Bugün ücretsiz';

  @override
  String get marketPersistentTickets => 'Kalıcı';

  @override
  String get marketTotalTickets => 'Toplam';

  @override
  String get marketEarnMoreTitle => 'Daha fazla kazan';

  @override
  String get marketDailyFreeTicketsBody =>
      'Her gün gece yarısı (Türkiye saati) 3 ücretsiz bilet.';

  @override
  String get marketEmailVerificationBody =>
      'Tek seferlik bonus için e-postanı doğrula — Profil\'e bak.';

  @override
  String get marketEnergySectionTitle => 'Enerji';

  @override
  String get marketPurchaseSectionTitle => 'Bilet satın al';

  @override
  String get marketPurchaseComingSoonBody =>
      'Bilet satın alma yakında geliyor — henüz bir ödeme sağlayıcısı bağlı değil.';

  @override
  String get marketBuyButton => 'Satın Al';

  @override
  String marketEnergyPackLabel(int amount) {
    return '$amount Enerji';
  }

  @override
  String marketTicketPackLabel(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: '$amount Bilet',
      one: '1 Bilet',
    );
    return '$_temp0';
  }

  @override
  String get marketPurchaseNotAvailableMessage =>
      'Satın alma bu sürümde henüz mevcut değil.';

  @override
  String get marketPurchaseSuccessMessage => 'Satın alma tamamlandı.';

  @override
  String get marketGoldSectionTitle => 'Gold Üyelik';

  @override
  String marketGoldActiveLabel(String date) {
    return 'Gold $date tarihine kadar aktif';
  }

  @override
  String get marketGoldInactiveLabel => 'Henüz Gold üye değilsin';

  @override
  String get marketGoldBenefitEnergyCap => 'Maksimum enerji: 20 → 40';

  @override
  String get marketGoldBenefitNoAds => 'Reklamlar kaldırılır';

  @override
  String get marketGoldBenefitBadge => 'Profilde Gold rozeti';

  @override
  String get marketGoldBenefitMore => 'Daha fazla Gold ayrıcalığı yakında';

  @override
  String get marketGoldSubscribeButton => 'Abone Ol';

  @override
  String get matchLobbySearchingOpponent => 'Rakip aranıyor…';

  @override
  String get matchResultWin => 'Kazandın!';

  @override
  String get matchResultLoss => 'Kaybettin';

  @override
  String get matchResultDraw => 'Berabere';

  @override
  String matchResultEloChange(String delta) {
    return '$delta Elo';
  }

  @override
  String get matchResultBackToHome => 'Ana sayfaya dön';

  @override
  String get tournamentComingSoonTitle => 'Turnuvalar Yakında';

  @override
  String get tournamentDescription =>
      'Ödüller için planlanmış turnuva eşleşmelerinde yarış — kendi ayrı Turnuva Elo\'nda takip edilir, Dereceli maçlarla asla karışmaz. Turnuvalar açıldığında katılım turnuva bileti gerektirecek.';

  @override
  String get tournamentTicketsLabel => 'Biletlerin';

  @override
  String get tournamentEloLabel => 'Turnuva Elo';

  @override
  String profileLevelLabel(int level) {
    return 'Sv. $level';
  }

  @override
  String get rankTierBronze => 'Bronz';

  @override
  String get rankTierSilver => 'Gümüş';

  @override
  String get rankTierGold => 'Altın';

  @override
  String get rankTierPlatinum => 'Platin';

  @override
  String get rankTierDiamond => 'Elmas';

  @override
  String get gameCatalogTitle => 'Oyunlar';

  @override
  String get gameStatusPlayable => 'Şimdi oyna';

  @override
  String get gameStatusPreview => 'Önizleme';

  @override
  String get startCountdownGo => 'BAŞLA!';

  @override
  String get gamePlayAgain => 'Yeniden Oyna';

  @override
  String get practiceModeSheetTitle => 'Nasıl oynamak istersin?';

  @override
  String get practiceModeSingleTitle => 'Tek Oyunculu';

  @override
  String get practiceModeSingleSubtitle =>
      'Kendi başına pratik yap — istediğin kadar oyna.';

  @override
  String get practiceModeHotSeatTitle => 'Aynı Telefon (2 Oyuncu)';

  @override
  String practiceModeHotSeatSubtitle(int rounds) {
    return 'Tek telefonda sırayla oynayın — $rounds turun sonunda en yüksek puan kazanır.';
  }

  @override
  String get practiceModeOnlineTitle => 'Online';

  @override
  String get practiceModeOnlineSubtitle =>
      'Rastgele bir rakibe karşı oyna. Enerji harcar.';

  @override
  String hotSeatPlayerOneTurn(int round, int totalRounds) {
    return '1. Oyuncu\'nun sırası · Tur $round/$totalRounds';
  }

  @override
  String hotSeatPlayerTwoTurn(int round, int totalRounds) {
    return '2. Oyuncu\'nun sırası · Tur $round/$totalRounds';
  }

  @override
  String get hotSeatHandoffTitle => 'Telefonu Ver';

  @override
  String get hotSeatHandoffBody =>
      'Telefonu 2. Oyuncuya ver. Aynı soruyu o da cevaplayacak.';

  @override
  String get hotSeatHandoffReady => 'Hazırım';

  @override
  String hotSeatRoundResultTitle(int round, int totalRounds) {
    return 'Tur $round/$totalRounds sonucu';
  }

  @override
  String hotSeatPlayerOneScore(int points, int maxPoints) {
    return '1. Oyuncu: $points / $maxPoints';
  }

  @override
  String hotSeatPlayerTwoScore(int points, int maxPoints) {
    return '2. Oyuncu: $points / $maxPoints';
  }

  @override
  String get hotSeatRoundWinnerPlayerOne => 'Bu turu 1. Oyuncu kazandı!';

  @override
  String get hotSeatRoundWinnerPlayerTwo => 'Bu turu 2. Oyuncu kazandı!';

  @override
  String get hotSeatRoundTie => 'Bu tur berabere';

  @override
  String get hotSeatMatchWinnerPlayerOne => 'Maçı 1. Oyuncu kazandı!';

  @override
  String get hotSeatMatchWinnerPlayerTwo => 'Maçı 2. Oyuncu kazandı!';

  @override
  String get hotSeatMatchTie => 'Maç berabere bitti';

  @override
  String hotSeatFinalScore(int playerOnePoints, int playerTwoPoints) {
    return 'Sonuç: $playerOnePoints - $playerTwoPoints';
  }

  @override
  String get hotSeatBackToGames => 'Oyunlara Dön';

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
  String get gameTeamIntersectionTitle => 'Takım Kesişimi';

  @override
  String get gameTeamIntersectionDescription =>
      'Bu 5 kulübün olabildiğince fazlasında oynamış bir oyuncu bul.';

  @override
  String get teamIntersectionPrompt =>
      'Bu kulüplerin en fazlasında hangi oyuncu oynadı?';

  @override
  String get teamIntersectionAnswerLabel => 'Oyuncu adı';

  @override
  String get teamIntersectionSubmit => 'Gönder';

  @override
  String teamIntersectionMatchCount(int count) {
    return '$count/5 kulüp eşleşti';
  }

  @override
  String get teamIntersectionNoMatch =>
      'Bu, gösterilen kulüplerin en az 2\'siyle eşleşmiyor.';

  @override
  String teamIntersectionBestAnswer(String name, int count) {
    return 'Bilinen en iyi cevap: $name ($count/5)';
  }

  @override
  String get gameGuessPlayerTitle => 'Kim Bu Futbolcu?';

  @override
  String get gameGuessPlayerDescription =>
      'Sırayla açılan ipuçlarından futbolcuyu tahmin et.';

  @override
  String get guessPlayerAnswerLabel => 'Oyuncu adı';

  @override
  String get guessPlayerSubmit => 'Tahmin et';

  @override
  String get guessPlayerRevealNext => 'Yeni ipucu aç (−100)';

  @override
  String get guessPlayerGiveUp => 'Cevabı göster';

  @override
  String guessPlayerClueNationality(String value) {
    return 'Uyruk: $value';
  }

  @override
  String guessPlayerCluePosition(String value) {
    return 'Mevki: $value';
  }

  @override
  String guessPlayerClueBirthYear(int value) {
    return 'Doğum yılı: $value';
  }

  @override
  String guessPlayerClueOneClub(String value) {
    return 'Oynadığı takım: $value';
  }

  @override
  String guessPlayerClueFullRoute(String value) {
    return 'Tam kariyer güzergahı: $value';
  }

  @override
  String guessPlayerCorrectAnswer(String name) {
    return 'İşte bu, $name!';
  }

  @override
  String guessPlayerRevealedAnswer(String name) {
    return 'Cevap $name idi.';
  }

  @override
  String get gameMissingClubTitle => 'Eksik Kulüp';

  @override
  String get gameMissingClubDescription =>
      'Bir oyuncunun kariyer güzergahındaki gizlenmiş kulübü bul.';

  @override
  String missingClubPrompt(String name) {
    return '$name kariyerinden hangi kulüp eksik?';
  }

  @override
  String get profileTitle => 'Profil';

  @override
  String get profilePlayerId => 'Oyuncu ID';

  @override
  String get profileEditDisplayName => 'Takma adı düzenle';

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
  String get profileStatsRankedElo => 'Dereceli Elo';

  @override
  String get profileStatsTournamentElo => 'Turnuva Elo';

  @override
  String get profileStatsWinPercent => 'Galibiyet %';

  @override
  String get profileStatsLossPercent => 'Mağlubiyet %';

  @override
  String get profileStatsTotalPoints => 'Toplam puan';

  @override
  String get profileBadgesTitle => 'Rozetler';

  @override
  String get profileMatchHistoryTitle => 'Maç geçmişi';

  @override
  String get profileFriendsTitle => 'Arkadaşlar';

  @override
  String get profileClanTitle => 'Klan';

  @override
  String get profileChangeAvatarTitle => 'Avatarı değiştir';

  @override
  String get profileAvatarTabUpload => 'Fotoğraf yükle';

  @override
  String get profileAvatarTabPresets => 'Avatar seç';

  @override
  String get profileAvatarChoosePhotoButton => 'Fotoğraf seç';

  @override
  String get profileAvatarInvalidType =>
      'Desteklenmeyen dosya türü — JPG veya PNG kullan.';

  @override
  String get profileAvatarTooLarge => 'Bu görsel çok büyük.';

  @override
  String get profileAvatarPickFailed => 'Bu görsel yüklenemedi.';

  @override
  String get profileAvatarSaveButton => 'Kaydet';

  @override
  String get profileBadgeEmptySlot => 'Boş alan';

  @override
  String get profileBadgeChooseSheetTitle => 'Bir rozet seç';

  @override
  String get profileBadgeNoneEarnedYet => 'Henüz hiç rozet kazanmadın.';

  @override
  String get badgeOneYearPlayer => '1 Yıllık Oyuncu';

  @override
  String get badgeFiveYearPlayer => '5 Yıllık Oyuncu';

  @override
  String get badgeWinStreak20 => '20 Galibiyet Serisi';

  @override
  String get badgeMatches100 => '100 Maç';

  @override
  String get badgeFirstTournament => 'İlk Turnuva';

  @override
  String get badgeGoalExpert => 'Gol Bilgini';

  @override
  String get profileSocialTitle => 'Bizi takip et';

  @override
  String get profileRateUsTitle => 'Üçikibir!\'i beğendin mi?';

  @override
  String get profileRateUsBody => 'Bize puan ver ve yorumunu paylaş.';

  @override
  String get profileRateUsButton => 'Uygulamayı puanla';

  @override
  String get profileFooterRights => 'Tüm hakları saklıdır.';

  @override
  String get profileVerifyChooseMethodTitle => 'Hesabını doğrula';

  @override
  String get profileVerifyEmailOption => 'E-postayı doğrula';

  @override
  String get profileVerifyPhoneOption => 'Telefon numarasını doğrula';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeLight => 'Açık';

  @override
  String get settingsThemeDark => 'Koyu';

  @override
  String get settingsThemeSystem => 'Sistem temasını kullan';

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

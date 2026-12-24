// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get languageName => 'Türkçe';

  @override
  String get projects => 'Projeler';

  @override
  String get apps => 'App\'lerim';

  @override
  String get settings => 'Ayarlar';

  @override
  String get newVideo => 'Yeni video';

  @override
  String get export => 'Dışa aktar';

  @override
  String get project => 'Proje';

  @override
  String get media => 'Malzemeler';

  @override
  String get language => 'Dil';

  @override
  String get narration => 'Anlatım';

  @override
  String get ready => 'Hazır';

  @override
  String get back => 'Geri';

  @override
  String get close => 'Kapat';

  @override
  String get select => 'Seç';

  @override
  String get change => 'Değiştir';

  @override
  String get resume => 'Devam et';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get delete => 'Sil';

  @override
  String get cannotUndo => 'Bu işlem geri alınamaz.';

  @override
  String get send => 'Gönder';

  @override
  String get claudeReady => 'Claude Code hazır';

  @override
  String get claudeWorking => 'Claude çalışıyor';

  @override
  String get claudeChecking => 'Claude Code aranıyor';

  @override
  String get storageFailed => 'Kayıtlara ulaşılamadı.';

  @override
  String get claudeMissing => 'Claude Code kurulu değil';

  @override
  String get bridgeMissing => 'reji-mcp bulunamadı';

  @override
  String get portTaken => 'Bağlantı portu dolu';

  @override
  String get noActivity => 'Henüz işlem yok';

  @override
  String get copy => 'Kopyala';

  @override
  String get copied => 'Kopyalandı';

  @override
  String percent(int value) {
    return '%$value';
  }

  @override
  String seconds(double value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String valueString = valueNumberFormat.format(value);

    return '$valueString sn';
  }

  @override
  String listEnd(String items, String last) {
    return '$items ve $last';
  }

  @override
  String deleteTitle(String name) {
    return '$name silinsin mi?';
  }

  @override
  String get activityNow => 'Son işlem az önce';

  @override
  String activityMinutes(int minutes) {
    return 'Son işlem $minutes dk önce';
  }

  @override
  String activityHours(int hours) {
    return 'Son işlem $hours sa önce';
  }

  @override
  String get appsAddApp => 'App ekle';

  @override
  String get appsProjectFolder => 'Proje klasörü';

  @override
  String get appsBrand => 'Marka';

  @override
  String get appsVideoFont => 'Yazı tipi';

  @override
  String get appsVideoFontNote =>
      'Mağaza görsellerinin başlıklarında kullanılır';

  @override
  String get appsTurkishSlogan => 'Türkçe slogan';

  @override
  String get appsEnglishSlogan => 'İngilizce slogan';

  @override
  String get appsSloganHint => 'Claude önerir';

  @override
  String get appsEmpty => 'Henüz app yok. App ekle ile proje klasörünü seç.';

  @override
  String get appsNoMedia => 'Henüz malzeme yok.';

  @override
  String appsMakeVideo(String app) {
    return '$app için video yap';
  }

  @override
  String appsProjectCount(int count) {
    return '$count proje';
  }

  @override
  String appsDeleteNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'App ve $count projesi Reji\'den kalkar, klasörüne dokunulmaz.',
      zero: 'App Reji\'den kalkar, klasörüne dokunulmaz.',
    );
    return '$_temp0';
  }

  @override
  String get editUndo => 'Geri al';

  @override
  String get editAddMedia => 'Malzeme ekle';

  @override
  String get editSplit => 'Böl';

  @override
  String get editZoom => 'Yakınlık';

  @override
  String get editToStart => 'Başa dön';

  @override
  String get editToEnd => 'Sona git';

  @override
  String get editPlay => 'Oynat';

  @override
  String get editPause => 'Duraklat';

  @override
  String get editSafeArea => 'Güvenli alan';

  @override
  String get editDetails => 'Özellikler';

  @override
  String get editShortenHook => 'Hook\'u kısalt';

  @override
  String get editShortenVideo => 'Videoyu kısalt';

  @override
  String get editLowerMusic => 'Müziği kıs';

  @override
  String get editMessageHint => 'Neyi değiştireyim?';

  @override
  String get editNothingSelected => 'Zaman çizelgesinden seç.';

  @override
  String get editClipLength => 'Süre';

  @override
  String get editFramed => 'Telefon çerçevesi';

  @override
  String get editMotion => 'Hareket';

  @override
  String get editAutomatic => 'Otomatik';

  @override
  String get editMediaStart => 'Kayıt başlangıcı';

  @override
  String get editAccentNote =>
      'Renkli olsun istediğin kelimeyi *yıldız* arasına al.';

  @override
  String get editTransitionSound => 'Geçiş sesi';

  @override
  String get editSpeakAgain => 'Yeniden seslendir';

  @override
  String get editSpeaking => 'Seslendiriliyor…';

  @override
  String get editAddText => 'Yazı';

  @override
  String get editAddTransition => 'Geçiş';

  @override
  String get editAddSpeech => 'Seslendirme';

  @override
  String get editNewText => 'Yeni yazı';

  @override
  String get editSpeechTitle => 'Seslendirme ekle';

  @override
  String get editSpeechNote => 'Oynatma çizgisinin olduğu yere eklenir';

  @override
  String get editSpeechHint => 'Ne söylensin?';

  @override
  String get editCloseGaps => 'Boşlukları kapat';

  @override
  String get editEmpty => 'Kurgu henüz boş.';

  @override
  String get editNoConversation =>
      'Claude\'a ne istediğini yaz, kurguyu burada canlı izle.';

  @override
  String get editAddingClip => 'Klip ekliyor';

  @override
  String get editAddingText => 'Yazı ekliyor';

  @override
  String get editAddingTransition => 'Geçiş ekliyor';

  @override
  String get editAddingVoice => 'Seslendiriyor';

  @override
  String get editAddingMusic => 'Müzik ekliyor';

  @override
  String get editAddToVideo => 'Videoya ekle';

  @override
  String get editNotAdded => 'Bazı dosyalar açılamadı.';

  @override
  String get editUseOwnVoice => 'Kendi ses kaydımı kullan';

  @override
  String get editDraftVoiceNote =>
      'Bu ses taslak. Apple, Mac\'in seslerinin paylaşılan veya ticari videolarda kullanılmasına izin vermiyor. Paylaşmadan önce Ayarlar\'dan gerçekçi sesi kurup yeniden seslendir ya da kendi kaydını ekle.';

  @override
  String get editVolume => 'Ses düzeyi';

  @override
  String get editMoving => 'Taşıyor';

  @override
  String get editTrimming => 'Süreyi ayarlıyor';

  @override
  String get editChanging => 'Değiştiriyor';

  @override
  String get editDeleting => 'Siliyor';

  @override
  String editCutSpeech(double seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String secondsString = secondsNumberFormat.format(seconds);

    return 'Sesin son $secondsString saniyesi duyulmuyor. Sonraki sesi ileri al ve bu klibi sağ kenarından uzat.';
  }

  @override
  String editAbout(String message, String clip, String start, String end) {
    return '$message\n(Seçili: $clip, $start - $end)';
  }

  @override
  String editShowTrack(String track) {
    return '$track katmanını aç';
  }

  @override
  String editHideTrack(String track) {
    return '$track katmanını kapat';
  }

  @override
  String editSelected(String clip) {
    return 'Seçili:  $clip';
  }

  @override
  String get exportBackToEditor => 'Editöre dön';

  @override
  String get exportFileName => 'Dosya adı';

  @override
  String get exportResolution => 'Çözünürlük';

  @override
  String get exportFrameRate => 'Kare hızı';

  @override
  String get exportQueued => 'Sırada';

  @override
  String get exportDone => 'Hazır';

  @override
  String get exportStop => 'Durdur';

  @override
  String get exportShowInFinder => 'Finder\'da göster';

  @override
  String get exportShots => 'magaza';

  @override
  String get exportNothing =>
      'Dışa aktarılacak bir şey yok. Önce videoyu veya mağaza görsellerini hazırla.';

  @override
  String get exportDraftVoice =>
      'Taslak ses var. Apple, Mac\'in seslerinin paylaşılan veya ticari videolarda kullanılmasına izin vermiyor. Paylaşacaksan kendi kaydını ekle ya da Anlatım katmanını kapat.';

  @override
  String get exportNoFolder => 'Çıktı klasörüne yazılamadı.';

  @override
  String exportShotCount(int count) {
    return '$count mağaza görseli';
  }

  @override
  String exportFailed(String details) {
    return 'Video oluşturulamadı: $details';
  }

  @override
  String get homeAll => 'Tümü';

  @override
  String get homeSearch => 'Ara';

  @override
  String get homeEmpty => 'Henüz video yok. Yeni video ile başla.';

  @override
  String get homeDeleteNote =>
      'Proje Reji\'den kalkar, app klasörüne dokunulmaz.';

  @override
  String get homeNoMatch => 'Eşleşen proje yok.';

  @override
  String get modelReel => 'Reel';

  @override
  String get modelStoreShots => 'Mağaza görselleri';

  @override
  String get modelReelAndShots => 'Reel + görseller';

  @override
  String get modelVoice => 'Sesli';

  @override
  String get modelTextOnly => 'Sadece yazı';

  @override
  String get modelFlutterProject => 'Flutter projesi';

  @override
  String get modelDraft => 'Taslak';

  @override
  String get modelRecording => 'Çekimde';

  @override
  String get modelTrackVideo => 'Video';

  @override
  String get modelTrackText => 'Yazı';

  @override
  String get modelTrackTransition => 'Geçiş';

  @override
  String get modelTrackMusic => 'Müzik';

  @override
  String get modelRecordedByClaude => 'Claude çekti';

  @override
  String get modelImage => 'Görsel';

  @override
  String get modelAudio => 'Ses';

  @override
  String get modelDraftVoice => 'Taslak ses';

  @override
  String get modelSpeech => 'Seslendirme';

  @override
  String get modelFade => 'Erit';

  @override
  String get modelSlide => 'Kaydır';

  @override
  String get modelPush => 'Yukarı it';

  @override
  String get modelZoomThrough => 'İçinden geç';

  @override
  String get modelFlip => 'Çevir';

  @override
  String get modelCircle => 'Daire';

  @override
  String get modelSlowZoom => 'Yavaş yaklaş';

  @override
  String get modelTilt => '3D dönüş';

  @override
  String get modelFloat => 'Süzül';

  @override
  String get modelRiseIn => 'Aşağıdan gel';

  @override
  String get modelStill => 'Sabit';

  @override
  String get modelWordByWord => 'Kelime kelime';

  @override
  String get modelPop => 'Zıpla';

  @override
  String get modelTypewriter => 'Daktilo';

  @override
  String modelFlutterProjectOn(String platforms) {
    return 'Flutter projesi, $platforms';
  }

  @override
  String modelFrameCount(int count) {
    return '$count kare';
  }

  @override
  String get newVideoNote => 'Metni, çekimi, sesi ve kurguyu Claude yapar.';

  @override
  String get newVideoStart => 'Başlat';

  @override
  String get newVideoPickFolder => 'Klasör seç';

  @override
  String get newVideoOutput => 'Ne yapsın?';

  @override
  String get newVideoGuidance => 'Yönlendirme (istersen)';

  @override
  String get newVideoGuidanceHint =>
      'Örneğin: grup sohbetini öne çıkar, 15 saniyeyi geçmesin';

  @override
  String get newVideoNoFolder => 'Klasör seçilmedi';

  @override
  String get newVideoPickFolderHint => 'Uygulamanın klasörünü seç.';

  @override
  String get newVideoRecognized => 'Tanındı';

  @override
  String get newVideoUnreadableFolder => 'Klasör okunamadı.';

  @override
  String get newVideoMissingFolder =>
      'App\'in klasörü bulunamadı. App\'lerim\'den yeniden seç.';

  @override
  String get newVideoNotFlutter => 'Bu klasörde Flutter projesi bulunamadı.';

  @override
  String newVideoTitle(String app) {
    return '$app tanıtımı';
  }

  @override
  String get productionStop => 'Durdur';

  @override
  String get productionOpenInEditor => 'Editörde aç';

  @override
  String get productionStopped => 'Durduruldu';

  @override
  String get productionMessageHint => 'Claude\'a yaz';

  @override
  String get productionYou => 'sen';

  @override
  String get productionInspect => 'Projeyi incele';

  @override
  String get productionScript => 'Metni yaz';

  @override
  String get productionRecord => 'Çekim yap';

  @override
  String get productionVoice => 'Seslendir';

  @override
  String get productionEdit => 'Kurgula';

  @override
  String get productionReview => 'Kontrol et';

  @override
  String get productionWaiting => 'Bekliyor';

  @override
  String get productionWorking => 'Claude çalışıyor';

  @override
  String get productionYourTurn => 'Claude seni bekliyor';

  @override
  String get productionNotInstalled =>
      'Claude Code veya reji-mcp bulunamadı. Çözümü README\'deki Sorun giderme bölümünde.';

  @override
  String get productionNotLoggedIn =>
      'Claude Code girişi yapılmamış. Terminalde bir kez claude yazıp giriş yap.';

  @override
  String get productionNoBridge =>
      'Claude, Reji\'ye bağlanamadı. Reji\'yi kapatıp açtıktan sonra mesajını yeniden gönder.';

  @override
  String get productionContinuePrompt =>
      'Kaldığın yerden devam et. Önce get_project ile son mesajlarıma bak.';

  @override
  String get productionThinking => 'Sıradaki adımı düşünüyor';

  @override
  String get productionTimeline => 'Zaman çizelgesi düzenleme';

  @override
  String get productionVoicing => 'Seslendirme';

  @override
  String get productionMusic => 'Müzik besteleme';

  @override
  String get productionChecking => 'Videoyu izleyip kontrol etme';

  @override
  String productionShot(String name) {
    return 'Mağaza görseli: $name';
  }

  @override
  String get productionBuilding => 'App derleniyor';

  @override
  String get productionBuilt => 'App derlendi';

  @override
  String productionReading(String file) {
    return '$file okunuyor';
  }

  @override
  String productionHasRead(String file) {
    return '$file okundu';
  }

  @override
  String productionSearching(String text) {
    return 'Kodda aranıyor: $text';
  }

  @override
  String productionSearched(String text) {
    return 'Kodda arandı: $text';
  }

  @override
  String productionWriting(String file) {
    return '$file yazılıyor';
  }

  @override
  String productionWrote(String file) {
    return '$file yazıldı';
  }

  @override
  String productionRecording(String scene) {
    return '$scene sahnesi çekiliyor';
  }

  @override
  String productionRecorded(String scene) {
    return '$scene sahnesi çekildi';
  }

  @override
  String productionStartPrompt(String title, int id) {
    return 'Reji\'deki \"$title\" videosunu yap (project_id: $id). Daha önce başlandıysa kaldığı yerden sürdür.';
  }

  @override
  String get productionClaudeStopped => 'Claude beklenmedik şekilde durdu.';

  @override
  String productionClaudeStoppedWith(String details) {
    return 'Claude durdu: $details';
  }

  @override
  String get settingsConnection => 'Claude bağlantısı';

  @override
  String get settingsPrivacy =>
      'Okuduğu kod ve ekran kareleri Claude\'a gider. Videolar Mac\'inde kalır.';

  @override
  String get settingsTerminalNote => 'Terminalden de kullanmak istersen';

  @override
  String get settingsPermissions => 'Claude\'un izinleri';

  @override
  String get settingsReadCode => 'Proje kodunu okusun';

  @override
  String get settingsReadCodeNote => 'Bir kopyasını okur, asıl koduna dokunmaz';

  @override
  String get settingsUseSimulator => 'Simülatörde app\'i açıp gezsin';

  @override
  String get settingsUseSimulatorNote => 'Kapalıysa kayıtları sen eklersin';

  @override
  String get settingsSkipScriptReview => 'Metni bana göstermeden çekime geçsin';

  @override
  String get settingsSkipScriptReviewNote =>
      'Kapalıysa senaryoyu önce sen onaylarsın';

  @override
  String get settingsTools => 'Araçlar';

  @override
  String get settingsChecking => 'Aranıyor';

  @override
  String get settingsNotInstalled => 'Kurulu değil';

  @override
  String get settingsSimulator => 'iOS simülatörü';

  @override
  String get settingsSimulatorPurpose => 'Kayıt ve ekran görüntüsü';

  @override
  String get settingsFlutterPurpose => 'App\'in kopyasını derleme ve gezme';

  @override
  String get settingsFfmpegPurpose => 'Birleştirme ve render';

  @override
  String get settingsVoiceover => 'Seslendirme';

  @override
  String get settingsNaturalVoiceNote =>
      'İnsan sesine çok yakın. Mac üzerinde çalışır, videoda yayınlanabilir';

  @override
  String get settingsMacVoiceNote =>
      'Apple bu sesleri paylaşılan videolarda yasaklıyor, yalnızca taslak için';

  @override
  String get settingsVoiceOffNote =>
      'Videolar yalnızca yazı ve müzikle hazırlanır';

  @override
  String get settingsNaturalVoice => 'Gerçekçi ses';

  @override
  String get settingsMacVoice => 'Mac sesi (taslak)';

  @override
  String get settingsCharacter => 'Seslendiren';

  @override
  String get settingsCharacterNote => 'Bütün videolarda aynı kişi konuşur';

  @override
  String get settingsDefne => 'Defne, sıcak';

  @override
  String get settingsMert => 'Mert, kendinden emin';

  @override
  String get settingsDerya => 'Derya, enerjik';

  @override
  String get settingsKaan => 'Kaan, sakin';

  @override
  String get settingsListen => 'Dinle';

  @override
  String get settingsPreparing => 'Hazırlanıyor';

  @override
  String get settingsVoiceModel => 'Ses modeli';

  @override
  String get settingsVoiceModelNote =>
      'VoxCPM2, Apache 2.0. Bir kez indirilir, sonra internetsiz çalışır';

  @override
  String get settingsNeedsUv => 'Önce terminalde \"brew install uv\" çalıştır';

  @override
  String get settingsNeedsAppleSilicon =>
      'Apple silikon işlemcili bir Mac gerekir';

  @override
  String get settingsDownload => 'İndir (3,2 GB)';

  @override
  String get settingsVoiceOff => 'Kapalı';

  @override
  String get settingsOutputFolder => 'Çıktı klasörü';

  @override
  String get settingsGeneral => 'Genel';

  @override
  String get settingsInterfaceLanguage => 'Arayüz dili';

  @override
  String get settingsLicense => 'Kaynak kodu açık, MIT + Commons Clause';

  @override
  String get settingsOpenGithub => 'GitHub\'da aç';

  @override
  String get settingsVoiceIsOff =>
      'Seslendirme kapalı. Ayarlar\'dan açabilirsin.';

  @override
  String get settingsVoiceUnreadable => 'Ses dosyası okunamadı.';

  @override
  String settingsDownloading(int percent) {
    return 'İndiriliyor, %$percent';
  }

  @override
  String settingsVoiceFailed(String details) {
    return 'Ses hazırlanamadı: $details';
  }

  @override
  String get settingsSystemLanguage => 'Sistem dili';

  @override
  String get shotsTitle => 'Mağaza görselleri';

  @override
  String get shotsNew => 'Yeni görseller';

  @override
  String get shotsNewNote => 'Ekranları çekip görselleri Claude tasarlar.';

  @override
  String get shotsNewHint =>
      'Örneğin: grup sohbetini öne çıkar, koyu renkler kullan';

  @override
  String get shotsNoProjects => 'Henüz görsel yok. Yeni görseller ile başla.';

  @override
  String shotsProjectTitle(String app) {
    return '$app görselleri';
  }

  @override
  String shotsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count görsel',
      zero: 'henüz görsel yok',
    );
    return '$_temp0';
  }

  @override
  String get shotsText => 'Yazı';

  @override
  String get shotsPhone => 'Telefon';

  @override
  String get shotsImage => 'Görsel';

  @override
  String get shotsLayoutTop => 'Yazı üstte';

  @override
  String get shotsLayoutBottom => 'Yazı altta';

  @override
  String get shotsLayoutTilted => '3D telefon';

  @override
  String get shotsLayoutClose => 'Yakın plan';

  @override
  String get shotsLayoutDuo => 'İki telefon';

  @override
  String get shotsNewTitle => 'Başlığını yaz';

  @override
  String get shotsNewText => 'Yazını buraya yaz';

  @override
  String get shotsAdd => 'Görsel ekle';

  @override
  String get shotsDuplicate => 'Çoğalt';

  @override
  String get shotsMoveUp => 'Öne al';

  @override
  String get shotsMoveDown => 'Arkaya al';

  @override
  String get shotsMoveLeft => 'Yukarı taşı';

  @override
  String get shotsMoveRight => 'Aşağı taşı';

  @override
  String get shotsCopyLanguage => 'Diğer dile kopyala';

  @override
  String get shotsExportOne => 'Bunu aktar';

  @override
  String get shotsExportAll => 'Hepsini aktar';

  @override
  String get shotsExporting => 'Aktarılıyor';

  @override
  String get shotsEmpty =>
      'Henüz görsel yok. Kendin ekleyebilir ya da Claude\'a \"mağaza görsellerini hazırla\" yazabilirsin.';

  @override
  String get shotsLayers => 'Katmanlar';

  @override
  String get shotsBackground => 'Arka plan';

  @override
  String get shotsPalettes => 'Hazır renkler';

  @override
  String get shotsLayout => 'Düzen';

  @override
  String get shotsApplyLayout => 'Yazıların kalır, yerleşim değişir';

  @override
  String get shotsColor => 'Renk';

  @override
  String get shotsColor2 => 'İkinci renk';

  @override
  String get shotsAngle => 'Geçiş yönü';

  @override
  String get shotsGlow => 'Yumuşak ışık';

  @override
  String get shotsApplyToAll => 'Bütün görsellere uygula';

  @override
  String get shotsFont => 'Yazı tipi';

  @override
  String get shotsFontSize => 'Boyut';

  @override
  String get shotsWeight => 'Kalınlık';

  @override
  String get shotsAlign => 'Hizalama';

  @override
  String get shotsLeft => 'Sol';

  @override
  String get shotsCenter => 'Orta';

  @override
  String get shotsRight => 'Sağ';

  @override
  String get shotsOwnImage => 'Kendi görselin';

  @override
  String get shotsBoxWidth => 'Kutu genişliği';

  @override
  String get shotsLineHeight => 'Satır aralığı';

  @override
  String get shotsOpacity => 'Opaklık';

  @override
  String get shotsTurn => 'Döndür';

  @override
  String get shotsTilt => '3D eğim';

  @override
  String get shotsFrame => 'Telefon çerçevesi';

  @override
  String get shotsFrameColor => 'Çerçeve rengi';

  @override
  String get shotsSource => 'Ekran';

  @override
  String get shotsMoment => 'Videonun anı';

  @override
  String get shotsPickImage => 'Bilgisayardan seç';

  @override
  String get shotsCorners => 'Köşe yuvarlaklığı';

  @override
  String get shotsAddFont => 'Yazı tipi yükle';

  @override
  String get shotsBadFont => 'Bu yazı tipi açılamadı.';

  @override
  String get shotsBadImage => 'Bu görsel açılamadı.';

  @override
  String get shotsNone => 'Seç';

  @override
  String get shotsRegular => 'Normal';

  @override
  String get shotsMedium => 'Orta';

  @override
  String get shotsSemiBold => 'Yarı kalın';

  @override
  String get shotsBold => 'Kalın';

  @override
  String get shotsExtraBold => 'Çok kalın';

  @override
  String get shotsNothingSelected =>
      'Düzenlemek için görseldeki yazıya, telefona ya da resme tıkla.';

  @override
  String get shotsClaudeHint =>
      'Claude\'a yaz: başlığı kısalt, renkleri değiştir…';

  @override
  String shotsAbout(String message, String id) {
    return '$message\n(Açık mağaza görseli: $id)';
  }

  @override
  String shotsExported(int count) {
    return '$count görsel aktarıldı';
  }

  @override
  String shotsFailed(String details) {
    return 'Görsel aktarılamadı: $details';
  }
}

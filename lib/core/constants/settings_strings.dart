import 'app_strings.dart';

abstract final class SettingsStrings {
  static const connection = 'Claude bağlantısı';
  static const privacy =
      "Okuduğu kod ve ekran kareleri Claude'a gider. Videolar Mac'inde kalır.";
  static const terminalNote = 'Terminalden de kullanmak istersen';
  static const permissions = "Claude'un izinleri";
  static const readCode = 'Proje kodunu okusun';
  static const readCodeNote = 'Bir kopyasını okur, asıl koduna dokunmaz';
  static const useSimulator = "Simülatörde app'i açıp gezsin";
  static const useSimulatorNote = 'Kapalıysa kayıtları sen eklersin';
  static const skipScriptReview = 'Metni bana göstermeden çekime geçsin';
  static const skipScriptReviewNote = 'Kapalıysa senaryoyu önce sen onaylarsın';
  static const tools = 'Araçlar';
  static const checking = 'Aranıyor';
  static const notInstalled = 'Kurulu değil';
  static const simulator = 'iOS simülatörü';
  static const simulatorPurpose = 'Kayıt ve ekran görüntüsü';
  static const flutter = 'Flutter';
  static const flutterPurpose = "App'in kopyasını derleme ve gezme";
  static const ffmpeg = 'FFmpeg';
  static const ffmpegPurpose = 'Birleştirme ve render';
  static const voiceover = 'Seslendirme';
  static const naturalVoiceNote =
      'İnsan sesine çok yakın. Mac üzerinde çalışır, videoda yayınlanabilir';
  static const macVoiceNote =
      "Apple bu sesleri paylaşılan videolarda yasaklıyor, yalnızca taslak için";
  static const voiceOffNote = 'Videolar yalnızca yazı ve müzikle hazırlanır';
  static const naturalVoice = 'Gerçekçi ses';
  static const macVoice = 'Mac sesi (taslak)';
  static const character = 'Seslendiren';
  static const characterNote = 'Bütün videolarda aynı kişi konuşur';
  static const defne = 'Defne, sıcak';
  static const mert = 'Mert, kendinden emin';
  static const derya = 'Derya, enerjik';
  static const kaan = 'Kaan, sakin';
  static const listen = 'Dinle';
  static const preparing = 'Hazırlanıyor';
  static const voiceModel = 'Ses modeli';
  static const voiceModelNote =
      'VoxCPM2, Apache 2.0. Bir kez indirilir, sonra internetsiz çalışır';
  static const needsUv = 'Önce terminalde "brew install uv" çalıştır';
  static const needsAppleSilicon = 'Apple silikon işlemcili bir Mac gerekir';
  static const download = 'İndir (3,2 GB)';
  static const voiceSampleTr =
      'Merhaba! Ben videolarını seslendireceğim. Nasıl, beğendin mi?';
  static const voiceOff = 'Kapalı';
  static const outputFolder = 'Çıktı klasörü';
  static const general = 'Genel';
  static const interfaceLanguage = 'Arayüz dili';
  static const turkish = 'Türkçe';
  static const english = 'English';
  static const license = 'Açık kaynak, MIT lisansı';
  static const openGithub = "GitHub'da aç";

  static String downloading(double progress) =>
      'İndiriliyor, %${(progress * 100).floor()}';

  static const voiceIsOff = "Seslendirme kapalı. Ayarlar'dan açabilirsin.";
  static const voiceUnreadable = 'Ses dosyası okunamadı.';

  static String voiceFailed(String details) => 'Ses hazırlanamadı: $details';

  static String version(String version) => '${AppStrings.appName} $version';
}

abstract final class ExportStrings {
  static const backToEditor = 'Editöre dön';
  static const fileName = 'Dosya adı';
  static const resolution = 'Çözünürlük';
  static const frameRate = 'Kare hızı';
  static const hd = '720 × 1280';
  static const fullHd = '1080 × 1920';
  static const uhd = '2160 × 3840';
  static const fps30 = '30 fps';
  static const fps60 = '60 fps';
  static const queued = 'Sırada';
  static const done = 'Hazır';
  static const stop = 'Durdur';
  static const showInFinder = "Finder'da göster";

  /// Part of a folder name.
  static const shots = 'magaza';
  static const nothing =
      'Dışa aktarılacak bir şey yok. Önce videoyu veya mağaza görsellerini hazırla.';
  static const draftVoice =
      "Taslak ses var. Apple, Mac'in seslerinin paylaşılan veya ticari videolarda kullanılmasına izin vermiyor. Paylaşacaksan kendi kaydını ekle ya da Anlatım katmanını kapat.";
  static const noFolder = 'Çıktı klasörüne yazılamadı.';

  static String shotCount(int count) => '$count mağaza görseli';

  static String failed(String details) => 'Video oluşturulamadı: $details';

  static String percent(double value) => '%${(value * 100).round()}';
}

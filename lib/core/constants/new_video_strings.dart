abstract final class NewVideoStrings {
  static const note = 'Metni, çekimi, sesi ve kurguyu Claude yapar.';
  static const start = 'Başlat';
  static const pickFolder = 'Klasör seç';
  static const output = 'Ne yapsın?';
  static const guidance = 'Yönlendirme (istersen)';
  static const guidanceHint =
      'Örneğin: grup sohbetini öne çıkar, 15 saniyeyi geçmesin';
  static const noFolder = 'Klasör seçilmedi';
  static const pickFolderHint = 'Videosu çekilecek uygulamanın klasörünü seç.';
  static const recognized = 'Tanındı';
  static const unreadableFolder = 'Klasör okunamadı.';
  static const missingFolder =
      "App'in klasörü bulunamadı. App'lerim'den yeniden seç.";
  static const notFlutter = 'Bu klasörde Flutter projesi bulunamadı.';

  static String titleFor(String app, int number) =>
      number == 1 ? '$app tanıtımı' : '$app tanıtımı $number';
}

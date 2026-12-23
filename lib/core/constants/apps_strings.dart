abstract final class AppsStrings {
  static const addApp = 'App ekle';
  static const projectFolder = 'Proje klasörü';
  static const brand = 'Marka';
  static const videoFont = 'Yazı tipi';
  static const videoFontNote = 'Mağaza görsellerinin başlıklarında kullanılır';
  static const turkishSlogan = 'Türkçe slogan';
  static const englishSlogan = 'İngilizce slogan';
  static const sloganHint = 'Claude önerir';
  static const empty = 'Henüz app yok. App ekle ile proje klasörünü seç.';
  static const noMedia = 'Henüz malzeme yok.';

  static String makeVideoFor(String app) => '$app için video yap';

  static String projectCount(int count) => '$count proje';

  static String deleteNote(int projects) => projects == 0
      ? "App Reji'den kalkar, klasörüne dokunulmaz."
      : "App ve $projects projesi Reji'den kalkar, klasörüne dokunulmaz.";
}

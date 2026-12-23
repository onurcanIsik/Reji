abstract final class ProductionStrings {
  static const stop = 'Durdur';
  static const openInEditor = 'Editörde aç';
  static const stopped = 'Durduruldu';
  static const messageHint = "Claude'a yaz";
  static const you = 'sen';
  static const inspect = 'Projeyi incele';
  static const script = 'Metni yaz';
  static const record = 'Çekim yap';
  static const voice = 'Seslendir';
  static const edit = 'Kurgula';
  static const review = 'Kontrol et';
  static const waiting = 'Bekliyor';
  static const working = 'Claude çalışıyor';
  static const yourTurn = 'Claude seni bekliyor';
  static const notInstalled =
      'Claude Code veya reji-mcp bulunamadı. Çözümü README\'deki Sorun giderme bölümünde.';
  static const notLoggedIn =
      'Claude Code girişi yapılmamış. Terminalde bir kez claude yazıp giriş yap.';
  static const noBridge =
      "Claude, Reji'ye bağlanamadı. Reji'yi kapatıp açtıktan sonra mesajını yeniden gönder.";
  static const continuePrompt =
      'Kaldığın yerden devam et. Önce get_project ile son mesajlarıma bak.';

  static const thinking = 'Sıradaki adımı düşünüyor';
  static const timeline = 'Zaman çizelgesi düzenleme';
  static const voicing = 'Seslendirme';
  static const music = 'Müzik besteleme';
  static const checking = 'Videoyu izleyip kontrol etme';

  static String shot(String name) => 'Mağaza görseli: $name';

  static String building({required bool isDone}) =>
      isDone ? 'App derlendi' : 'App derleniyor';

  static String reading(String file, {required bool isDone}) =>
      '$file ${isDone ? 'okundu' : 'okunuyor'}';

  static String searching(String text, {required bool isDone}) =>
      'Kodda ${isDone ? 'arandı' : 'aranıyor'}: $text';

  static String editing(String file, {required bool isDone}) =>
      '$file ${isDone ? 'yazıldı' : 'yazılıyor'}';

  static String recording(String scene, {required bool isDone}) =>
      '$scene sahnesi ${isDone ? 'çekildi' : 'çekiliyor'}';

  static String startPrompt(String title, int id) =>
      'Reji\'deki "$title" videosunu yap (project_id: $id). Daha önce '
      'başlandıysa kaldığı yerden sürdür.';

  static String claudeStopped(String details) => details.isEmpty
      ? 'Claude beklenmedik şekilde durdu.'
      : 'Claude durdu: $details';
}

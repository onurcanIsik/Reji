abstract final class EditStrings {
  static const undo = 'Geri al';
  static const addMedia = 'Malzeme ekle';
  static const split = 'Böl';
  static const zoom = 'Yakınlık';
  static const toStart = 'Başa dön';
  static const toEnd = 'Sona git';
  static const play = 'Oynat';
  static const pause = 'Duraklat';
  static const safeArea = 'Güvenli alan';
  static const details = 'Özellikler';
  static const shortenHook = "Hook'u kısalt";
  static const shortenVideo = 'Videoyu kısalt';
  static const lowerMusic = 'Müziği kıs';
  static const messageHint = 'Neyi değiştireyim?';
  static const nothingSelected = 'Zaman çizelgesinden seç.';
  static const clipLength = 'Süre';

  static const framed = 'Telefon çerçevesi';
  static const motion = 'Hareket';
  static const automatic = 'Otomatik';
  static const mediaStart = 'Kayıt başlangıcı';
  static const accentNote =
      'Renkli olsun istediğin kelimeyi *yıldız* arasına al.';
  static const transitionSound = 'Geçiş sesi';
  static const speakAgain = 'Yeniden seslendir';
  static const speaking = 'Seslendiriliyor…';
  static const addText = 'Yazı';
  static const addTransition = 'Geçiş';
  static const addSpeech = 'Seslendirme';
  static const newText = 'Yeni yazı';
  static const speechTitle = 'Seslendirme ekle';
  static const speechNote = 'Oynatma çizgisinin olduğu yere eklenir';
  static const speechHint = 'Ne söylensin?';
  static const closeGaps = 'Boşlukları kapat';
  static const storeShots = 'Mağaza görselleri';

  static const videoFormat = '1080 × 1920, 30 fps';
  static const empty = 'Kurgu henüz boş.';
  static const noConversation =
      "Claude'a ne istediğini yaz, kurguyu burada canlı izle.";
  static const addingClip = 'Klip ekliyor';
  static const addingText = 'Yazı ekliyor';
  static const addingTransition = 'Geçiş ekliyor';
  static const addingVoice = 'Seslendiriyor';
  static const addingMusic = 'Müzik ekliyor';
  static const addToVideo = 'Videoya ekle';
  static const notAdded = 'Bazı dosyalar açılamadı.';
  static const useOwnVoice = 'Kendi ses kaydımı kullan';
  static const draftVoiceNote =
      "Bu ses taslak. Apple, Mac'in seslerinin paylaşılan veya ticari videolarda kullanılmasına izin vermiyor. Paylaşmadan önce Ayarlar'dan gerçekçi sesi kurup yeniden seslendir ya da kendi kaydını ekle.";
  static const volume = 'Ses düzeyi';
  static const moving = 'Taşıyor';
  static const trimming = 'Süreyi ayarlıyor';
  static const changing = 'Değiştiriyor';
  static const deleting = 'Siliyor';

  static String cutSpeech(double seconds) =>
      'Sesin son ${seconds.toStringAsFixed(1)} saniyesi duyulmuyor. '
      'Sonraki sesi ileri al ve bu klibi sağ kenarından uzat.';

  /// Tells Claude which clip the message is about.
  static String about(String message, String clip, String start, String end) =>
      '$message\n(Seçili: $clip, $start - $end)';

  static String zoomPercent(double value) => '$zoom %${(value * 100).round()}';

  static String showTrack(String track) => '$track katmanını aç';

  static String hideTrack(String track) => '$track katmanını kapat';

  static String selected(String clip) => 'Seçili:  $clip';
}

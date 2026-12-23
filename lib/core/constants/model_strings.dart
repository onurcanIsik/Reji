abstract final class ModelStrings {
  static const reel = 'Reel';
  static const storeShots = 'Mağaza görselleri';
  static const reelAndShots = 'İkisi de';
  static const turkishCode = 'TR';
  static const englishCode = 'EN';
  static const bothLanguages = 'TR + EN';
  static const voice = 'Sesli';
  static const textOnly = 'Sadece yazı';
  static const flutterProject = 'Flutter projesi';
  static const draft = 'Taslak';
  static const recording = 'Çekimde';
  static const trackVideo = 'Video';
  static const trackText = 'Yazı';
  static const trackTransition = 'Geçiş';
  static const trackMusic = 'Müzik';
  static const recordedByClaude = 'Claude çekti';
  static const image = 'Görsel';
  static const audio = 'Ses';
  static const draftVoice = 'Taslak ses';
  static const speech = 'Seslendirme';
  static const fade = 'Erit';
  static const slide = 'Kaydır';
  static const push = 'Yukarı it';
  static const zoomThrough = 'İçinden geç';
  static const flip = 'Çevir';
  static const circle = 'Daire';
  static const slowZoom = 'Yavaş yaklaş';
  static const tilt = '3D dönüş';
  static const float = 'Süzül';
  static const riseIn = 'Aşağıdan gel';
  static const still = 'Sabit';
  static const wordByWord = 'Kelime kelime';
  static const pop = 'Zıpla';
  static const typewriter = 'Daktilo';

  static String music(String name, double volume) =>
      '$name, %${(volume * 100).round()}';

  static String flutterProjectOn(List<String> platforms) {
    if (platforms.isEmpty) return flutterProject;
    if (platforms.length == 1) return '$flutterProject, ${platforms.single}';
    final head = platforms.sublist(0, platforms.length - 1).join(', ');
    return '$flutterProject, $head ve ${platforms.last}';
  }

  static String frameCount(int count) => '$count kare';
}

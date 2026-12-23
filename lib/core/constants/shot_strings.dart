abstract final class ShotStrings {
  static const title = 'Mağaza görselleri';
  static const appStore = 'App Store';
  static const googlePlay = 'Google Play';
  static const text = 'Yazı';
  static const phone = 'Telefon';
  static const image = 'Görsel';
  static const layoutTop = 'Yazı üstte';
  static const layoutBottom = 'Yazı altta';
  static const layoutTilted = '3D telefon';
  static const layoutClose = 'Yakın plan';
  static const layoutDuo = 'İki telefon';
  static const newTitle = 'Başlığını yaz';
  static const newText = 'Yazını buraya yaz';
  static const add = 'Görsel ekle';
  static const duplicate = 'Çoğalt';
  static const moveUp = 'Öne al';
  static const moveDown = 'Arkaya al';
  static const moveLeft = 'Yukarı taşı';
  static const moveRight = 'Aşağı taşı';
  static const copyLanguage = 'Diğer dile kopyala';
  static const exportOne = 'Bunu aktar';
  static const exportAll = 'Hepsini aktar';
  static const exporting = 'Aktarılıyor';
  static const empty =
      "Henüz görsel yok. Kendin ekleyebilir ya da Claude'a \"mağaza görsellerini hazırla\" yazabilirsin.";
  static const layers = 'Katmanlar';
  static const background = 'Arka plan';
  static const palettes = 'Hazır renkler';
  static const layout = 'Düzen';
  static const applyLayout = 'Yazıların kalır, yerleşim değişir';
  static const color = 'Renk';
  static const color2 = 'İkinci renk';
  static const angle = 'Geçiş yönü';
  static const glow = 'Yumuşak ışık';
  static const applyToAll = 'Bütün görsellere uygula';
  static const font = 'Yazı tipi';
  static const fontSize = 'Boyut';
  static const weight = 'Kalınlık';
  static const align = 'Hizalama';
  static const left = 'Sol';
  static const center = 'Orta';
  static const right = 'Sağ';
  static const ownImage = 'Kendi görselin';
  static const boxWidth = 'Kutu genişliği';
  static const lineHeight = 'Satır aralığı';
  static const opacity = 'Opaklık';
  static const turn = 'Döndür';
  static const tilt = '3D eğim';
  static const frame = 'Telefon çerçevesi';
  static const frameColor = 'Çerçeve rengi';
  static const source = 'Ekran';
  static const moment = 'Videonun anı';
  static const pickImage = 'Bilgisayardan seç';
  static const corners = 'Köşe yuvarlaklığı';
  static const addFont = 'Yazı tipi yükle';
  static const badFont = 'Bu yazı tipi açılamadı.';
  static const badImage = 'Bu görsel açılamadı.';
  static const hexHint = '#RRGGBB';
  static const none = 'Seç';
  static const regular = 'Normal';
  static const medium = 'Orta';
  static const semiBold = 'Yarı kalın';
  static const bold = 'Kalın';
  static const extraBold = 'Çok kalın';
  static const nothingSelected =
      'Düzenlemek için görseldeki yazıya, telefona ya da resme tıkla.';

  static const claudeHint = "Claude'a yaz: başlığı kısalt, renkleri değiştir…";

  /// Tells Claude which image is open.
  static String about(String message, String id) =>
      '$message\n(Açık mağaza görseli: $id)';

  static String exported(int count) => '$count görsel aktarıldı';
  static String failed(String details) => 'Görsel aktarılamadı: $details';
}

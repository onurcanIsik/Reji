abstract final class AppStrings {
  static const appName = 'Reji';
  static const claude = 'Claude';
  static const claudeCode = 'Claude Code';
  static const projects = 'Projeler';
  static const apps = "App'lerim";
  static const settings = 'Ayarlar';
  static const newVideo = 'Yeni video';
  static const export = 'Dışa aktar';
  static const project = 'Proje';
  static const media = 'Malzemeler';
  static const language = 'Dil';
  static const narration = 'Anlatım';
  static const ready = 'Hazır';
  static const back = 'Geri';
  static const close = 'Kapat';
  static const select = 'Seç';
  static const change = 'Değiştir';
  static const resume = 'Devam et';
  static const cancel = 'Vazgeç';
  static const delete = 'Sil';
  static const cannotUndo = 'Bu işlem geri alınamaz.';
  static const send = 'Gönder';
  static const claudeReady = 'Claude Code hazır';
  static const claudeWorking = 'Claude çalışıyor';
  static const claudeChecking = 'Claude Code aranıyor';
  static String deleteTitle(String name) => '$name silinsin mi?';

  static const storageFailed = 'Kayıtlara ulaşılamadı.';
  static const claudeMissing = 'Claude Code kurulu değil';
  static const bridgeMissing = 'reji-mcp bulunamadı';
  static const portTaken = 'Bağlantı portu dolu';
  static const noActivity = 'Henüz işlem yok';
  static const copy = 'Kopyala';
  static const copied = 'Kopyalandı';

  static String lastActivity(int minutes) => switch (minutes) {
    0 => 'Son işlem az önce',
    < 60 => 'Son işlem $minutes dk önce',
    _ => 'Son işlem ${minutes ~/ 60} sa önce',
  };
}

# Güvenlik

## Açık bildirme

Güvenlik açığını herkese açık bir issue'da yazma. Bunun yerine deponun **Security** sekmesindeki [Report a vulnerability](https://github.com/onurcanIsik/Reji/security/advisories/new) düğmesini kullan. Etkilenen sürümü (commit), nasıl oluştuğunu ve sence neye yol açtığını yaz.

Düzeltmeler yalnızca `main` dalına yapılır.

## Reji nasıl çalışır?

Bir açık ararken bilmen gerekenler:

- Reji, Claude Code'u ve derleme araçlarını başlatabilmek için macOS sandbox'ı **olmadan** çalışır.
- Uygulama ile `reji-mcp` yalnızca `127.0.0.1:47810` üzerinden konuşur. İstekler özel bir başlık taşımak zorundadır, bu yüzden bir web sayfası bağlantıyı kullanamaz. Aynı Mac'te çalışan başka programlara karşı ek bir koruma yoktur.
- Claude projenin **kopyasında** çalışır. Kopyanın dışındaki dosyaları okuyamaz, terminal komutu çalıştıramaz. Ama kopyada yazdığı kodu Reji derler ve simülatörde çalıştırır.
- Reji'nin kendisi internete yalnızca ses modelini ve onu çalıştıran Python paketlerini indirirken bağlanır.

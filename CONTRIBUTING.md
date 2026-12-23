# Katkıda bulunma

Reji'ye zaman ayırdığın için teşekkürler. Hata bildirimi, fikir ve pull request'lerin hepsi işe yarar.

## Başlamadan önce

- **Hata mı buldun?** [Hata bildirimi](https://github.com/onurcanIsik/Reji/issues/new?template=hata.yml) aç. Nasıl oluştuğunu adım adım yazman çözümü çok hızlandırır.
- **Büyük bir değişiklik mi düşünüyorsun?** Önce bir issue aç, kod yazmadan yöntemi konuşalım.
- **Güvenlik açığı mı?** Herkese açık issue açma, [SECURITY.md](SECURITY.md)'deki yolu izle.

## Geliştirme ortamı

[README'deki kurulumu](README.md#kurulum) yaptıktan sonra:

```sh
flutter pub get
flutter run -d macos
```

`reji-mcp` derleme sırasında uygulamanın içine konur. `packages/` altında bir şey değiştirdiysen uygulamayı yeniden derlemen gerekir, hot reload yetmez.

## Kod düzeni

Her özellik `lib/features/<ad>/` altında durur:

| Klasör | İçerik |
| --- | --- |
| `repo/` | `<ad>_repo.dart` (veri), `<ad>_state.dart` (durum), `<ad>_provider.dart` (Riverpod) |
| `services/` | Dış dünyayla konuşan kod: arayüz `i_<ad>_service.dart`, uygulaması `<ad>_service.dart` |
| `view/` | Ekranlar ve pencereler |
| `widgets/` | O özelliğe ait parçalar |

Birkaç kural:

- Arayüzdeki yazılar `lib/core/constants/` altındaki dosyalarda durur, widget'ların içine yazılmaz.
- Renk, boşluk ve yazı stilleri `lib/core/theme/reji_theme.dart`'tan gelir.
- Yorumlar kısa ve İngilizce, yalnızca koddan anlaşılmayan bir sebep varsa.
- Claude'un okuduğu metinler (MCP açıklamaları, hata mesajları) İngilizce, kullanıcının gördükleri Türkçe.
- Veritabanını değiştiriyorsan `storage_schema.dart`'taki sürümü artır ve eski sürümden geçişi yaz.

Yapının geri kalanı [docs/mimari.md](docs/mimari.md)'de.

## Göndermeden önce

```sh
dart format lib test packages
flutter analyze
flutter test
(cd packages/reji_mcp && dart test)
```

Aynı kontroller pull request'te de çalışır. Yeni bir davranış ekliyorsan testini de ekle. Arayüz değişikliğinde ekran görüntüsü koyarsan incelemesi kolaylaşır.

Katkıların [MIT lisansıyla](LICENSE) yayımlanır.

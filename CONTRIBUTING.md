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

- Arayüzdeki yazılar `lib/l10n/` altındaki ARB dosyalarında durur, widget'ların içine yazılmaz. Widget'ta `context.l10n`, `BuildContext` olmayan yerde `L10n.current` kullan. Yeni yazıyı bütün dillere ekle, eksik kalırsa test hata verir.
- Renk, boşluk ve yazı stilleri `lib/core/theme/reji_theme.dart`'tan gelir.
- Yorumlar kısa ve İngilizce, yalnızca koddan anlaşılmayan bir sebep varsa.
- Claude'un okuduğu metinler (MCP açıklamaları, hata mesajları) İngilizce, kullanıcının gördükleri seçtiği dilde.
- Veritabanını değiştiriyorsan `storage_schema.dart`'taki sürümü artır ve eski sürümden geçişi yaz.

### Yeni dil ekleme

1. `lib/l10n/app_en.arb` dosyasını `app_<kod>.arb` adıyla kopyala (örneğin `app_de.arb`), `@@locale` değerini değiştir ve metinleri çevir. `{count}` gibi yer tutucular aynı kalmalı.
2. `flutter gen-l10n` çalıştır ve oluşan dosyaları da commit'e ekle.
3. Dil kodunu `macos/Runner/Info.plist` içindeki `CFBundleLocalizations` listesine ekle.

Dil, Ayarlar'daki listede kendiliğinden görünür. macOS menüsünü de çevirmek istersen `macos/Runner/tr.lproj/MainMenu.strings` örneğine bak.

Yapının geri kalanı [docs/mimari.md](docs/mimari.md)'de.

## Göndermeden önce

```sh
dart format lib test packages
flutter analyze
flutter test
(cd packages/reji_mcp && dart test)
```

Aynı kontroller pull request'te de çalışır. Yeni bir davranış ekliyorsan testini de ekle. Arayüz değişikliğinde ekran görüntüsü koyarsan incelemesi kolaylaşır.

## Lisans

Reji [MIT + Commons Clause](LICENSE) ile yayımlanır, yani uygulamanın kendisi satılamaz. Pull request açarak katkını MIT lisansıyla verdiğini kabul edersin. Katkın Reji'nin içinde MIT + Commons Clause ile yayımlanır.

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/logo/horizontal_on_dark.png">
  <img src="assets/logo/horizontal_on_light.png" alt="Reji" width="240">
</picture>

**Flutter uygulaman için tanıtım videosu ve mağaza görselleri. Klasörünü seç, gerisini kendi Claude Code'un yapsın.**

[![CI](https://github.com/onurcanIsik/Reji/actions/workflows/ci.yml/badge.svg)](https://github.com/onurcanIsik/Reji/actions/workflows/ci.yml)
[![Lisans: MIT + Commons Clause](https://img.shields.io/badge/lisans-MIT%20%2B%20Commons%20Clause-2EC4B6.svg)](LICENSE)
![macOS 12+](https://img.shields.io/badge/macOS-12%2B-10202B.svg)
![Flutter 3.47+](https://img.shields.io/badge/Flutter-3.47%2B-10202B.svg)

**Türkçe** · [English](README.en.md)

[Kurulum](#kurulum) · [Kullanım](#kullanım) · [Sorun giderme](#sorun-giderme) · [Nasıl çalışır?](docs/mimari.md) · [Katkı](CONTRIBUTING.md)

</div>

![Reji'nin video editörü](docs/images/editor.png)

Reji, kaynak kodu açık ve ücretsiz bir macOS uygulaması. Claude projeni inceler, video metnini yazar, uygulamanı simülatörde açıp sahneleri çeker, seslendirir ve kurgular. Sen de olan biteni canlı izler, istediğin yeri elle ya da Claude'a yazarak değiştirirsin.

<table>
<tr>
<td width="280"><img src="docs/images/ornek-video.gif" alt="Reji ile hazırlanmış 13 saniyelik örnek video" width="260"></td>
<td>

**Bu videoyu Claude, Reji içinde kurguladı.**

Çekilmiş sahnelerden yazıları, telefon hareketlerini, geçişleri, seslendirmeyi ve müziği tek mesajla hazırladı. GIF'te ses yok, dışa aktarılan videoda var.

Aynı mesajla aşağıdaki mağaza görsellerini de yaptı.

</td>
</tr>
</table>

![Reji ile hazırlanmış dört mağaza görseli](docs/images/magaza-gorselleri.png)

> [!NOTE]
> Reji geliştirme aşamasında. İndirilebilir sürüm henüz yok, şimdilik kaynaktan derlemen gerekiyor. Yalnızca iOS desteği olan Flutter projeleriyle çalışır.

## Özellikler

**Video**
- Sahneler, uygulamanın bir kopyasından iOS simülatöründe çekilir.
- Telefon çerçevesi, yanında yazı varken de ekrana tamamen sığar.
- Telefon için beş, yazılar için dört hareket. İstediğin kelimeyi vurgu rengiyle yazabilirsin.
- Altı geçiş (eritme, kaydırma, yukarı itme, içinden geçme, çevirme, daire) ve geçiş sesleri.
- 720p, 1080p ya da 4K, 30 ya da 60 fps. Türkçe ve İngilizce için ayrı video.

**Seslendirme ve müzik**
- Mac'inde çalışan, insan sesine yakın dört ses: Defne, Mert, Derya ve Kaan. Türkçe ve İngilizce konuşurlar.
- Müziği Reji üretir: sakin, sıcak ya da hareketli.
- Kendi ses kaydını ve müziğini de ekleyebilirsin.

**Mağaza görseli editörü**
- Yazı, telefon ve resim katmanları. Hepsini sürükleyebilir, boyutlandırabilir ve döndürebilirsin.
- Yedi yazı tipi ve kendi yazı tipini yükleme.
- Hazır düzenler, renk paletleri, çerçeve rengi ve 3D telefon.
- App Store (1290 × 2796) ve Google Play (1080 × 1920) için tek tek ya da topluca PNG.

**Elle kurgu**
- Klipleri sürükle, kırp, böl, sırala ve boşlukları kapat.
- Yazı, geçiş ve seslendirme ekle, metni değiştirip yeniden seslendir.
- Claude çalışırken imlecini zaman çizelgesinde izle, beğenmediğin adımı geri al.

## Kurulum

### Gerekenler

| Araç | Not |
| --- | --- |
| macOS 12 veya üstü | Gerçekçi ses için Apple Silicon |
| [Flutter](https://docs.flutter.dev/get-started/install/macos) 3.47 veya üstü | Dart 3.13.7+ |
| Xcode ve CocoaPods | iOS simülatörüyle birlikte |
| FFmpeg | `brew install ffmpeg` |
| [Claude Code](https://claude.com/claude-code) | Kurduktan sonra terminalde bir kez `claude` yazıp giriş yap |
| uv (isteğe bağlı) | Gerçekçi ses için: `brew install uv` |

### Çalıştır

```sh
git clone https://github.com/onurcanIsik/Reji.git
cd Reji
flutter pub get
flutter run -d macos
```

Her şey hazırsa sol altta **Claude Code hazır** yazar.

### Gerçekçi sesi kur

**Ayarlar → Seslendirme**'den ses modelini indir. Yaklaşık 3,2 GB yer kaplar ve bir kez iner. İlk seslendirmede gereken Python paketleri de indiği için biraz beklersin, sonrası birkaç saniye sürer.

## Kullanım

1. **Yeni video**'ya bas, uygulamanın klasörünü seç. Yanında mağaza görsellerini de isteyebilirsin. Yalnızca görsel istiyorsan **Mağaza görselleri → Yeni görseller**'den başla.
2. **Başlat** de. Claude projeni inceler ve metni yazar. Ayarlar'dan izin vermediysen çekimden önce onayını ister.
3. Sahneler çekilirken ortadaki telefondan izle. İlk derleme birkaç dakika sürebilir.
4. Kurgu başlayınca editör kendiliğinden açılır. İstediğini elle değiştir ya da Claude'a yaz: "müziği kıs", "ilk yazıyı kısalt".
5. Görselleri soldaki menüden, **Mağaza görselleri**'nde düzenle.
6. **Dışa aktar**. Dosyalar varsayılan olarak `~/Movies/Reji` klasörüne kaydedilir.

Arayüz Türkçe ve İngilizce. Reji, Mac'inin dilini izler: Mac'in Türkçeyse Türkçe, değilse İngilizce açılır. **Ayarlar → Genel**'den değiştirebilirsin. Claude, ona hangi dilde yazarsan o dilde yanıt verir.

Kullanım, kendi Claude hesabının limitinden düşer.

![Mağaza görseli editörü](docs/images/magaza-editoru.png)

### Yayınlamadan önce

- **Gerçekçi ses** videolarda yayınlanabilir. Model (VoxCPM2) Apache 2.0 lisanslıdır.
- **Mac sesi yalnızca taslaktır.** Apple'ın lisansı bu seslere kişisel ve ticari olmayan kullanım için izin verir. Paylaşacağın videoda kullanma.
- Claude sesi duyamaz. Videoyu paylaşmadan önce telaffuzu bir kez dinle.
- Eklediğin müziğin ve görsellerin kullanım hakkı sende olmalı.

### Terminalden kullanmak istersen

Reji açıkken kendi Claude Code oturumundan da projelerini yönetebilirsin. Bunun için **Ayarlar → Claude bağlantısı**'ndaki komutu kopyalayıp terminalde bir kez çalıştır.

## Gizlilik ve izinler

- Projelerin, videoların ve ayarların Mac'inde kalır. Reji'nin sunucusu ve hesabı yoktur.
- Claude'un okuduğu kod ve kontrol ettiği ekran kareleri, Claude Code üzerinden Anthropic'e gider.
- Claude, uygulamanın bir kopyasında çalışır, asıl projene dokunmaz ve terminal komutu çalıştıramaz. Derlemeyi ve kaydı onun isteğiyle Reji yapar.
- Kopyada derlenen kodda Claude'un değişiklikleri de bulunur ve bu kod Mac'inde, simülatörde çalışır.
- Kod okuma ve çekim izinlerini Ayarlar'dan kapatabilirsin.
- Seslendirme Mac'inde yapılır. İnternet yalnızca modeli ve paketlerini indirirken gerekir.
- Reji, Claude Code'u başlatabilmek için macOS sandbox'ı olmadan çalışır.

Güvenlik açığı bildirmek için [SECURITY.md](SECURITY.md)'ye bak.

## Sorun giderme

| Belirti | Çözüm |
| --- | --- |
| "Claude Code kurulu değil" | Claude Code'u kur, bir kez giriş yap ve Reji'yi yeniden aç. |
| "reji-mcp bulunamadı" | `flutter clean` çalıştırıp yeniden derle. `reji-mcp` uygulamayla birlikte derlenir. |
| "Bağlantı portu dolu" | Reji'nin ikinci bir kopyası açık olabilir, onu kapat. |
| "Claude, Reji'ye bağlanamadı" | Reji'yi kapatıp aç ve mesajını yeniden gönder. |
| Çekim başlamıyor | Projenin kendi başına `flutter run` ile simülatörde açıldığından emin ol. |
| Ses modeli kurulmuyor | `brew install uv` çalıştır ve boş yerini kontrol et. |

Çözemezsen [bir issue aç](https://github.com/onurcanIsik/Reji/issues/new/choose).

## Geliştirme

| Klasör | İçerik |
| --- | --- |
| `lib/` | macOS uygulaması |
| `lib/core/scene/` | Önizleme ile dışa aktarmanın ortak çizim motoru |
| `packages/reji_core` | Uygulama ile MCP sunucusunun ortak kodu |
| `packages/reji_mcp` | Claude'un Reji'ye bağlandığı MCP sunucusu |

Mimari için [docs/mimari.md](docs/mimari.md)'ye, kurallar ve kontroller için [CONTRIBUTING.md](CONTRIBUTING.md)'ye, son değişiklikler için [CHANGELOG.md](CHANGELOG.md)'ye bak. Hata bildirimi, öneri ve pull request'lere açığız.

## Lisans

Reji [MIT + Commons Clause](LICENSE) ile lisanslıdır.

- **Serbest:** Reji'yi kullanmak, değiştirmek ve ücretsiz paylaşmak. Yaptığın videolar ve görseller senindir: satabilir, ücretli uygulamanı onlarla tanıtabilir, başkalarına ücretli video hazırlayabilirsin.
- **Yasak:** Reji'yi, değiştirilmiş ya da adı değişmiş bir sürümünü veya ona erişimi satmak.

Bağlayıcı olan [LICENSE](LICENSE) dosyasındaki metindir. Birlikte gelen yazı tiplerinin ve indirilen ses modelinin lisansları [THIRD_PARTY.md](THIRD_PARTY.md)'de.

Reji bağımsız bir projedir, Anthropic'le bir bağı yoktur. Claude, Anthropic'in ticari markasıdır.

# Reji nasıl çalışır?

```
Reji (Flutter, macOS)
 ├─ başlatır ──► claude --print …        projenin kopyasında çalışır
 │                 └─► reji-mcp           Claude'un gördüğü komutlar (stdio)
 │                       └─ HTTP ──► 127.0.0.1:47810 ──► Reji
 ├─ derler ve kaydeder ──► Flutter + iOS simülatörü
 ├─ seslendirir ──► uv + Python (VoxCPM2)
 └─ dışa aktarır ──► FFmpeg
```

## Bir videonun yolu

1. **Proje kopyalanır.** Reji uygulamanın klasörünün bir kopyasını çıkarır. Claude yalnızca bu kopyayı okur ve değiştirir.
2. **Claude çalışır.** Reji kullanıcının kendi Claude Code'unu başlatır ve yanına `reji-mcp`'yi verir. Claude ne yapacağını [server.dart](../packages/reji_mcp/lib/src/server.dart)'taki yönergeden öğrenir.
3. **Komutlar Reji'ye gelir.** `ClaudeNotifier.handle` isteği alır, `ClaudeRepo` ve `StudioTools` yerine getirir. Her yanıt zaman çizelgesinin son hâlini ve kullanıcının yeni mesajlarını taşır, çünkü kullanıcı aynı anda elle düzenleme yapabilir.
4. **Sahneler çekilir.** Claude kopyaya bir demo giriş noktası yazar, Reji onu derleyip simülatörde oynatır ve ekranı kaydeder.
5. **Kurgu yapılır.** Değişiklikler önce veritabanına yazılır, sonra editörde Claude'un imleciyle oynatılır.
6. **Dışa aktarılır.**

## Çizim motoru

`lib/core/scene/` önizleme ile dışa aktarmanın ortak kodudur.

- `VideoPlan` klipleri parçalara böler ve herhangi bir anda ekranda ne olduğunu söyler.
- `composeScene` o anı katmanlara çevirir: arka plan, telefon, yazı. Hareketler ve geçişler burada hesaplanır.
- Önizleme bu katmanları widget'a dönüştürür. Dışa aktarma aynı katmanları bir `Canvas`'a çizer ve ham kareleri FFmpeg'e verir.

Yeni bir geçiş eklemek için: `TransitionKind`'a değer, `scene.dart`'taki `_transition`'a hareketi, `music_service.dart`'a sesi, `server.dart`'a adı.

Mağaza görselleri `Shot` modelinde durur ve `shot_painter.dart` ile çizilir. Konum ve boyutlar görselin oranı olarak saklanır, bu sayede aynı tasarım iki mağazanın ölçüsünde de çalışır.

## Dosyalar nerede?

`~/Library/Application Support/com.buson.reji/` altında:

| Yol | İçerik |
| --- | --- |
| `reji.db` | Projeler, zaman çizelgesi, görseller, ayarlar (SQLite) |
| `projects/<id>/` | Projenin kopyası, kayıtlar, sesler |
| `voice/` | İndirilen ses modeli |
| `fonts/` | Eklediğin yazı tipleri |

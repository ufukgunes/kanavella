# Performans ölçümleri (K17)

Ölçüm: `flutter test test/performance_test.dart` (Dart VM, JIT, test ortamı), Windows 11 geliştirme makinesi, 2026-12-17.
Girdi: özgün papağan görseli 1200 × 1200, hedef 500 × 500 ilmek, en çok 120 renk, üç palet modu (Detaylı, Ekonomik, Elimdekiler) aynı çalıştırmada, Dengeli temizleme, demo katalog (164 renk).

| Aşama | Başlangıç (ms, toplam süreden) |
| --- | --- |
| Örnekleme | 22 |
| Renk azaltma (k-means++) | 534 |
| İplik eşleme (CIEDE2000) | 778 |
| Temizleme | 1 695 |
| Bitti | **3 056** |

| Ölçüm | Sonuç |
| --- | --- |
| Elde edilen renk | 66 (demo katalog 164 renk; 120 merkezin bir kısmı aynı ipliğe düşer ve birleştirilir) |
| Ortalama / %95 ΔE00 (hücre örneği ↔ iplik) | 5,00 / 9,57 |
| 250 000 hücrede tüm satırları işaretleme + ilerleme özeti | 32 ms |
| İstatistik (izole ilmek, satır renk değişimi) | 11 ms |

## Android öykünücüsü (profil modu, 2026-12-18)

Komut: `flutter drive --profile --driver=test_driver/integration_test.dart --target=integration_test/k17_device_test.dart -d <cihaz>`. Ortam: Android 15 (API 35) x86_64 öykünücüsü, 4 çekirdek, yazılımsal GPU (SwiftShader), Windows 11 ana makine. Üretim uygulamadaki gibi ayrı Isolate'te (`EngineRunner`), aynı 1200 × 1200 papağan girdisiyle.

| Ölçüm | Sonuç |
| --- | --- |
| 500 × 500, 120 renk, üç palet modu | **5,9 sn** (66 renk) |
| 200 × 200, 60 renk, üç palet modu | 1,3 sn |
| 500'lük iş 300 ms sonra iptal + 200'lük yeni iş | Yeni iş 0,9 sn'de biter (iptal edilen Isolate CPU tutmaz); yalnız son nesil kabul edilir |
| Süreç belleği (RSS) | Başlangıç 185 MB, üretim sırasında tepe 219 MB, test boyunca en yüksek 237 MB |
| 500 × 500 desende yakınlaştır/kaydır, 122 kare | build p50/p90 = 2,3 / 8,5 ms; raster p50/p90 = 83 / 129 ms |

Raster süresi yazılımsal GPU'dan kaynaklanır ve gerçek cihaz yerine geçmez; build süresi (Dart tarafı) kare bütçesinin içindedir. Gerçek telefonda aynı komutla ölçülmelidir.

## İptal ve yeniden üretme

`test/acceptance_extra_test.dart` → "K17 iptal ve yeniden üretme": 400 × 400 iş başlatılır, hemen ardından 120 × 120 iş başlatılır ve ilki iptal edilir. İptal edilen iş hata ile biter, arayüz yalnız en son nesli (`latestGeneration`) kabul eder; eski sonuç yeni işi ezmez. Mobil/masaüstünde iş ayrı Isolate'te çalışır ve iptalde öldürülür; web'de aşamalar arasında kontrolü bırakan kooperatif iptal kullanılır (D22).

## İlerleme videosu (2026-12-30)

48 × 36 desen, 6 saniye (180 kare). Hazırlama süresi / dosya boyutu:

| Boyut | Chrome (Windows 11 geliştirme makinesi) | Android öykünücüsü (API 35, GitHub) | iPhone simülatörü (GitHub) |
| --- | --- | --- | --- |
| 720 × 720 | 1,0 sn / 288 KB | 3,2–3,6 sn / 950 KB | 4,8 sn / 615 KB |
| 1080 × 1920 | 2,0 sn / 510 KB | 5,2–6,7 sn / 1443 KB | 13,3 sn / 988 KB |

Öykünücü ve simülatör sayıları hata ayıklama derlemesindendir ve paylaşılan sunucuda ölçüldü; telefon hakkında fikir vermez. Gerçek telefonda ölçülmedi. Ölçüm: web için `tool/web_video_check.dart`, cihaz için `integration_test/film_device_test.dart` (sonuç `build/integration_response_data.json`).

## Bellek

500 × 500 için kalıcı veri: grid ve temel grid 2 × 500 KB (Uint16), ilerleme/koruma/düzenleme maskeleri 3 × 31 KB (bit), hücre kaynak örneği 750 KB (RGB8). Çalışma görüntüsü en çok 2048 px kenar (≈ 16 MB RGBA, yalnız üretim sırasında). Çizimde renk görüntüsü 500 × 500 RGBA (1 MB) ve sembol atlası tek doku olarak tutulur; ilmekler `drawRawAtlas` ile tek çağrıda çizilir.

## Ölçülmeyenler

- Gerçek Android/iOS telefonda ölçülmedi (yalnız öykünücü; GPU yazılımsal). Aynı ölçüm `integration_test/k17_device_test.dart` ile bağlı cihazda tekrarlanabilir.
- Web (dart2js/wasm) üretim süresi ölçülmedi; JS'de VM'den 2–4 kat yavaş olması beklenir.

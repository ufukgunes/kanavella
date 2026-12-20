# Motor değerlendirmesi

`dart run tool/engine_eval.dart` çıktısı. 31 özgün örnek kodla çizilir (grenli ve hafif bulanık), 80 × 60 ilmek ve en çok 20 renkle demo kataloğa eşlenir. Harici fotoğraf veya rakip görseli kullanılmaz.

- **ΔE ort. / %95:** kaynak hücre ile iplik rengi arasındaki CIEDE2000 farkı (dengeli temizleme).
- **İzole:** dört yanında aynı renk bulunmayan tek ilmek sayısı, ayrıntılı → dengeli → kolay.
- **Kenar:** kaynakta belirgin açıklık değişimlerinin desende kalan yüzdesi, aynı sırayla.

![Kaynak, ayrıntılı, dengeli, kolay](engine_eval.png)

| Grup | Örnek | Renk | ΔE ort. | ΔE %95 | İzole | Kenar % |
| --- | --- | --- | --- | --- | --- | --- |
| Yüz | Yüz 1 | 17 | 3,9 | 5,9 | 205 → 186 → 172 | 95 → 94 → 94 |
| Yüz | Yüz 2 | 17 | 3,5 | 5,7 | 203 → 184 → 168 | 100 → 100 → 99 |
| Yüz | Yüz 3 | 15 | 6,0 | 9,6 | 154 → 131 → 122 | 92 → 92 → 91 |
| Yüz | Yüz 4 | 17 | 3,9 | 6,0 | 145 → 131 → 121 | 94 → 93 → 92 |
| Yüz | Yüz 5 | 18 | 3,5 | 5,4 | 262 → 205 → 190 | 100 → 100 → 99 |
| Tüy | Hayvan 1 | 16 | 6,3 | 8,9 | 305 → 279 → 258 | 94 → 94 → 93 |
| Tüy | Hayvan 2 | 17 | 4,3 | 6,4 | 364 → 328 → 305 | 98 → 98 → 98 |
| Tüy | Hayvan 3 | 16 | 3,7 | 5,9 | 374 → 283 → 260 | 94 → 94 → 94 |
| Tüy | Hayvan 4 | 13 | 3,4 | 5,6 | 279 → 231 → 201 | 92 → 92 → 90 |
| Tüy | Hayvan 5 | 16 | 6,3 | 9,2 | 332 → 262 → 231 | 98 → 98 → 98 |
| Çiçek | Papatya | 12 | 4,2 | 8,2 | 167 → 141 → 129 | 95 → 95 → 94 |
| Çiçek | Gül | 8 | 4,6 | 8,2 | 118 → 103 → 95 | 96 → 98 → 98 |
| Çiçek | Lavanta | 14 | 3,4 | 6,5 | 652 → 601 → 568 | 92 → 92 → 92 |
| Çiçek | Ayçiçeği | 12 | 4,5 | 7,7 | 108 → 93 → 83 | 85 → 83 → 83 |
| Çiçek | Lale tarlası | 19 | 4,9 | 8,9 | 340 → 310 → 290 | 90 → 90 → 91 |
| Yazı | Koyu yazı | 14 | 1,9 | 3,4 | 174 → 155 → 146 | 100 → 100 → 99 |
| Yazı | Açık yazı | 16 | 4,0 | 5,6 | 332 → 287 → 270 | 99 → 99 → 99 |
| Yazı | Çiçekli yazı | 17 | 3,0 | 7,0 | 231 → 209 → 195 | 93 → 93 → 93 |
| Yazı | Küçük yazı | 14 | 1,0 | 3,4 | 255 → 241 → 236 | 100 → 100 → 100 |
| İnce çizgi | Tekne | 15 | 3,9 | 5,5 | 59 → 56 → 55 | 100 → 100 → 100 |
| İnce çizgi | Dallar | 9 | 5,1 | 6,3 | 207 → 171 → 152 | 98 → 96 → 95 |
| İnce çizgi | Bisiklet | 12 | 2,2 | 3,7 | 319 → 256 → 243 | 100 → 100 → 100 |
| İnce çizgi | Geometrik | 18 | 0,8 | 3,9 | 867 → 762 → 687 | 92 → 92 → 92 |
| Soluk | Sisli tepeler | 5 | 3,8 | 7,7 | 23 → 0 → 0 | 100 → 100 → 100 |
| Soluk | Bebek pastel | 12 | 2,2 | 2,8 | 51 → 38 → 24 | 100 → 100 → 100 |
| Soluk | Kumsal | 10 | 2,5 | 3,2 | 26 → 12 → 10 | 100 → 100 → 100 |
| Soluk | Beyaz güller | 8 | 2,5 | 3,5 | 166 → 98 → 93 | 100 → 100 → 100 |
| Kontrast | Siluet | 14 | 5,2 | 7,7 | 120 → 116 → 112 | 99 → 99 → 99 |
| Kontrast | Satranç | 14 | 1,3 | 4,0 | 86 → 80 → 78 | 100 → 100 → 100 |
| Kontrast | Gece şehri | 15 | 4,6 | 5,8 | 517 → 493 → 493 | 99 → 99 → 99 |
| Kontrast | Canlı balonlar | 18 | 4,7 | 8,3 | 118 → 92 → 82 | 84 → 84 → 84 |

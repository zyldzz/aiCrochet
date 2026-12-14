## Baseline Sonuçları (Hafta 9)

Tarih: 2 Aralık 2026. Fine-tuning yapılmamış model, few-shot istemle (şema + 1 örnek) 12 fotoğrafta denendi.

## Kurulum

- Model: Qwen3-VL-4B-Instruct (fp16), Google Colab T4 GPU
- Veri: 4 parça x 3 fotoğraf = 12 fotoğraf (kırmızı daire sc, mavi/turkuaz daire hdc, yeşil daire dc, pembe kare sc). Etiketler elle yazıldı.
- İstem: İngilizce görev tanımı, JSON biçimi, izin verilen stitch kodları ve fotoğrafı çekilmeyen bir parçadan (turuncu kare) tek örnek. Fotoğraf uzun kenarı 1024 px'e küçültüldü, do_sample=False.
- Ham çıktılar: results/baseline_qwen3vl_4b.json. Puanlama: python -m src.score results/baseline_qwen3vl_4b.json data/labels

## Sonuçlar

**Metrik Sonuç**

- Geçerli JSON 12/12 (%100)
- Şemaya uygun 12/12 (%100)
- Şekil doğruluğu 12/12 (%100)
- Renk doğruluğu 9/12 (%75)
- Başlangıç türü (magic ring / foundation chain) 10/12 (%83)
- Stitch türü kümesi tam eşleşme 0/12 (%0)
- Sıra sayısı doğru 0/12 (%0)
- Sıra başına stitch sayısı eşleşmesi 3/63 (%5)
- Kural motorundan geçen 12/12 (%100)
- Ortalama süre (T4) 6,5 sn / fotoğraf

## Gözlemler

- Biçim ve şekil kolay: Model her fotoğrafta geçerli, şemaya uygun JSON üretti ve şekli 12/12 doğru buldu.

- Renk ışığa duyarlı: 3 hata: mavi/turkuaz daire bir fotoğrafta "gray", pembe kare iki fotoğrafta "red" olarak okundu. Aynı ipin rengi farklı ışıkta farklı görünüyor.

- Başlangıç türünde tutarsızlık: Kare olarak tanıdığı iki fotoğrafta magic_ring yazdı. Kare/dikdörtgen foundation chain ile başlar.

- Asıl zayıflık sıra ve stitch: Model 12 fotoğrafın hepsinde aynı tek sırayı ("6 sc, total 6") yazdı. Bu, istemdeki biçim örneğinin ilk satırının aynısı. Fotoğraftaki halkaları veya sıraları saymıyor, artış (inc) ve stitch türlerini (hdc, dc) ayırt etmiyor. Sıra başına stitch eşleşmesindeki 3 doğru, kırmızı dairenin ilk sırasının (6 sc) tesadüfen aynı olmasından geliyor.

- Kural motoru tek başına yetmez: Tek sıralı pattern kendi içinde tutarlı olduğu için kural motoru 12/12'sini geçirdi. Kural motoru iç tutarlılığı denetler, fotoğrafla uyumu değil. Bu yüzden iki katman da gerekli: modelin doğruluğu (fine-tuning ile iyileştirilecek) ve kural motoru (yapısal hataları yakalar).

## Sınırlılıklar

12 fotoğraf, 4 parça: sonuçlar eğilim gösterir, istatistiksel kesinlik değil.
Yalnızca Qwen3-VL-4B denendi. Qwen3.5-4B ve Gemma 4 E4B sırada.
Ön işlemli girdi ile baseline (plandaki (b) durumu) henüz yapılmadı.

## Fine-tuning için hedef

Şekil, JSON geçerliliği ve biçim zaten yüksek. İyileşmenin ölçüleceği yerler: stitch türü, sıra sayısı, sıra başına stitch eşleşmesi ve renk.

## İstem varyantı (B) — 14 Aralık 2026

İstem A'daki biçim örneği kaldırıldı. İstem B yalnızca alan tariflerini içerir, örnek çıktı yoktur ve modelden sıraları tek tek saymasını, stitch yüksekliğine bakmasını ister. Aynı model, aynı 12 fotoğraf. Ham çıktılar: `results/baseline_qwen3vl_4b_istem_b.json`.

| Metrik                 | A (örnekli) | B (örneksiz) |
| ---------------------- | ----------- | ------------ |
| Geçerli JSON / şema    | 12/12       | 12/12        |
| Şekil                  | 12/12       | 12/12        |
| Renk                   | 9/12        | 8/12         |
| Başlangıç türü         | 10/12       | 12/12        |
| Stitch türü kümesi     | 0/12        | 0/12         |
| Sıra sayısı doğru      | 0/12        | 0/12         |
| Sıra başına stitch     | 3/63        | 5/63         |
| Kural motorundan geçen | 12/12       | 12/12        |
| Ortalama süre          | 6,5 sn      | 7,4 sn       |

Gözlemler:

1. Örnek çıktının kaldırılması sıra sayısını düzeltmedi: model B'de de her fotoğrafa tek sıra yazdı (daire için "6 sc", kare için "1 sc"). Sorun yalnızca örneği kopyalamak değil, modelin halkaları/sıraları saymaması.
2. Başlangıç türü B'de 12/12 oldu (A'da 10/12). Örnek, bu alanda modeli yanlış yönlendirmişti.
3. Renk 8/12: pembe kare iki fotoğrafta "red", turkuaz daire "gray" ve "light blue" okundu. "light blue"/"teal" katı eşleşmede hata sayılıyor.
4. Kural motoru yine 12/12 geçirdi, tek sıralı çıktı kendi içinde tutarlı olduğu için.

Sonuç: İstem değişikliği sıra sayısı ve stitch türünü iyileştirmedi. Bu iki alan için fine-tuning gerekli görünüyor.

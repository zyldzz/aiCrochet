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

## Sayma teşhisi — 14 Aralık 2026

Modelden iki ayrı soru soruldu (JSON yok): "kaç halka/sıra görünüyor?" ve "ana stitch hangisi: sc, hdc, dc?". Aynı model ve 12 fotoğraf. Karelerde ilk sıra zincir olduğu için gerçek değer etiketteki sıra sayısı − 1 alındı.

| Soru              | Doğru | Not                                                                                                               |
| ----------------- | ----- | ----------------------------------------------------------------------------------------------------------------- |
| Sıra/halka sayısı | 1/12  | Aynı parçanın üç fotoğrafına farklı sayılar verdi (circle01: 3, 5, 3)                                             |
| Ana stitch türü   | 6/12  | 12 fotoğrafın hepsine "sc" dedi; doğrular yalnızca gerçek cevabın sc olduğu 6 fotoğraf. hdc ve dc ayırt edilemedi |

Sonuç: Model hem sıra sayamıyor hem stitch yüksekliğini ayırt edemiyor, soruyu parçalara bölmek bunu çözmüyor. Fine-tuning'in ölçeceği asıl iki beceri bunlar. Veri genişletirken halkaların net görüneceği fotoğraflar ve daha fazla sıralı parça gerekli.

## Qwen3.5-4B ile istem B — 16 Aralık 2026

Aynı 12 fotoğraf, aynı istem (B), düşünme modu kapalı, fp16, `max_new_tokens=800`. Ham çıktı dosyası kayboldu, bu yüzden repoda yok; aşağıdaki değerler deney sırasında kaydedilen sonuçlardır.

| Metrik                   | Qwen3-VL-4B         | Qwen3.5-4B          |
| ------------------------ | ------------------- | ------------------- |
| Geçerli JSON             | 12/12               | 4/12                |
| Başlangıç türü           | 12/12               | 3/12                |
| Kural motorundan geçen   | 12/12               | 3/12                |
| Sayma testi: sıra sayısı | 1/12                | 0/12                |
| Sayma testi: stitch türü | 6/12 (hepsine "sc") | 6/12 (hepsine "sc") |
| Süre / fotoğraf          | 7,4 sn              | 50 sn               |

Gözlemler:

1. 8 fotoğrafta JSON geçersiz çıktı. Ham çıktı incelendiğinde model durmuyor: gerçekte 3–4 sıra olan parça için 12. ve 13. sıralara kadar, stitch sayıları katlanarak (192, 384) uydurulmuş sıralar yazıyor. 800 token dolunca JSON yarım kalıyor.
2. Sayma ve stitch türünde Qwen3-VL'den farksız: sıra sayısını bilemiyor (çoğu fotoğrafa "10"), tüm fotoğraflara "sc" diyor. Stitch türündeki 6/12, gerçek cevabın zaten sc olduğu fotoğraflardan geliyor.
3. Fine-tuning için Qwen3-VL-4B tercih edildi: biçim güvenilirliği, hız ve QLoRA desteği.

Sınırlılık: tek istem, greedy çözümleme, fp16. Qwen3.5 için daha yüksek token sınırı veya `repetition_penalty` denenmedi.

## Ön işlemli girdi ile baseline (koşul b) — 16 Aralık 2026

Aynı model (Qwen3-VL-4B), aynı istem (B), aynı 12 fotoğraf. Tek fark: fotoğraf modele verilmeden önce (1) EXIF yönü uygulandı, (2) ortadan kare kırpıldı, (3) otomatik kontrast (%1 kırpmalı) uygulandı. Ham çıktılar: `results/baseline_qwen3vl_4b_on_isleme_b.json`.

| Metrik                   | B (ön işlemsiz) | B + ön işlem |
| ------------------------ | --------------- | ------------ |
| Geçerli JSON / şekil     | 12/12           | 12/12        |
| Renk                     | 8/12            | 9/12         |
| Başlangıç türü           | 12/12           | 12/12        |
| Stitch türü kümesi       | 0/12            | 0/12         |
| Sıra sayısı doğru        | 0/12            | 0/12         |
| Sıra başına stitch       | 5/63            | 4/63         |
| Kural motorundan geçen   | 12/12           | 11/12        |
| Sayma testi: sıra sayısı | 1/12            | 1/12         |
| Sayma testi: stitch türü | 6/12            | 6/12         |

Gözlemler:

1. Ön işlem hiçbir ölçütü anlamlı biçimde değiştirmedi. Renkteki +1 (8→9), 12 fotoğrafta gürültü sınırında. Pembe kare iki fotoğrafta yine "red" okundu.
2. Sıra sayısı ve stitch türü yine hatalı: model tek sıra yazıyor ve tüm fotoğraflara "sc" diyor. Sorun girdinin ışığı veya kadrajı değil, modelin bu beceriye sahip olmaması.
3. Kural motoru ilk kez gerçek bir model hatası yakaladı (`circle04_b`: model 4 sıra yazdı, sayılar kendi içinde tutarsız), bu yüzden geçen sayısı 11/12.

Sonuç: Basit ön işlem (kırpma + kontrast) sıra ve stitch sorununu çözmüyor. Bu iki becerinin fine-tuning ile öğretilmesi gerekiyor.

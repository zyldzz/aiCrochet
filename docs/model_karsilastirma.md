# Model karşılaştırması (12 fotoğraf, Colab T4, ince ayarsız)

| Ölçüt                  | Qwen3-VL-4B (istem B) | Qwen3-VL-4B (ön işlemli) | Qwen3.5-4B (istem B) |
| ---------------------- | --------------------- | ------------------------ | -------------------- |
| Geçerli JSON           | 12/12                 | 12/12                    | 4/12                 |
| Başlangıç türü doğru   | 12/12                 | 12/12                    | 3/12                 |
| Kural motoru geçişi    | 12/12                 | 11/12                    | 3/12                 |
| İlmek türü kümesi      | 0/12                  | 0/12                     | –                    |
| Sıra sayısı            | 0/12                  | 0/12                     | –                    |
| Süre (fotoğraf başına) | 7,4 sn                | 9,1 sn                   | 50 sn                |

**Sayma testi:** Qwen3-VL sıra sayısını 1/12, ilmek türünü 6/12 buldu. Qwen3.5 sıra sayısını 0/12, ilmek türünü 6/12 buldu. İkisi de ilmek türü sorusuna hep "sc" yanıtladı.

**Qwen3.5 hataları:** JSON hatalarının nedeni kontrolsüz sıra üretimi (192/384 ilmek) ve 800 token'da kesilmesi.

**Gemma 4 E4B:** 8B toplam parametre (BF16 ≈ 16 GB), T4'e fp16 ile sığmadığı için denenmedi.

**Karar:** Qwen3-VL-4B seçildi. İstem ve ön işleme sayma ve ilmek türü hatasını çözmediği için bahar dönemi LoRA/QLoRA ince ayarı gerekiyor.

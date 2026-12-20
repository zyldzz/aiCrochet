# Canlı demo denemeleri (19 Aralık 2026)

Model: Qwen3-VL-4B (ince ayarsız), Colab T4, Cloudflare tüneliyle `/analyze` endpoint'ine bağlı.
Akış: telefon → FastAPI (`/analyze`) → Colab modeli → `parse_model_output` → kural motoru.

| Fotoğraf                                     | Modelin cevabı                    | Gerçek               | Sonuç                          |
| -------------------------------------------- | --------------------------------- | -------------------- | ------------------------------ |
| Mavi daire                                   | daire, light blue, 1 sıra         | daire, mavi, 5 sıra  | şekil ✓, renk ✗, sıra sayısı ✗ |
| Pembe kare (kötü fotoğraf)                   | kare, kırmızı, 1 sıra             | kare, pembe, 10 sıra | şekil ✓, renk ✗, sıra sayısı ✗ |
| Örgü olmayan (kalem, yemek, ekran görüntüsü) | "geçerli pattern üretemedi" (422) | örgü yok             | hata yakalandı (3 denemede)    |

## Gözlemler

- Şekil tanıma çalışıyor. Sıra sayısı iki parçada da yanlış, baseline bulgusuyla aynı (sıra sayısı 0/12).
- Renk, baseline'daki katı eşleşmeye göre iki parçada da hatalı. Mavi dairede "light blue" gerçek renge yakın, kötü çekilmiş pembe karede ise "kırmızı" farklı bir renk.
- Örgü olmayan fotoğraflarda sistem hata veriyor, ancak bu kasıtlı bir tespit değil. Model başka bir fotoğrafta geçerli ama uydurma bir pattern da üretebilir. 3 örnek yeterli değil.
- Kural motoru uyarıları: (burayı dolduracağız)
- Süre: (burayı dolduracağız)

## Sonuç

Uçtan uca hat çalışıyor. Model içerik doğruluğunda (sıra sayısı, ilmek türü) yetersiz, bu yüzden bahar dönemindeki LoRA/QLoRA ince ayarı gerekli.

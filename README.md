# aiCrochet (StitchPal)

Tığ işi fotoğrafından yazılı ve görsel pattern üreten, yapay zeka destekli mobil uygulama (bitirme projesi).

## Klasörler

- `mobile_app/` Flutter uygulaması
- `schemas/` pattern JSON şeması (pydantic)
- `src/validate.py` şema ve kural motoru (sıra numarası, stitch sayısı, tüketim kontrolü)
- `data/images`, `data/labels` fotoğraf ve etiket çiftleri (başlangıç veri seti)
- `examples/` örnek pattern'ler (`bad_*.json` bilerek hatalı)
- `docs/` kapsam, stitch kütüphanesi, veri seti kuralları
- `tests/` kural motoru birim testleri

## Kullanım

```
python -m pip install pydantic pytest
python -m src.validate examples      # örnekleri kontrol et
python -m src.validate data/labels   # veri setini kontrol et
python -m pytest tests               # birim testleri
```

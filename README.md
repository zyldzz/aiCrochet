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
python -m pip install fastapi uvicorn python-multipart
python -m uvicorn src.api:app --reload   # API, http://127.0.0.1:8000/docs
python -m src.admin e-posta@adresi       # hesaba admin yetkisi ver (geri almak için sonuna --kaldir)
# Telefon USB ile bağlıyken: adb reverse tcp:8000 tcp:8000
```

from pathlib import Path

from fastapi import FastAPI, File, HTTPException, UploadFile

from schemas.pattern import Pattern
from src.validate import check_pattern

app = FastAPI(title="StitchPal API")

SAMPLE = Path(__file__).parent.parent / "examples" / "circle_basic.json"


@app.get("/health")
def health():
    return {"status": "ok"}


@app.post("/validate")
def validate(pattern: Pattern):
    errors = check_pattern(pattern)
    return {"ok": not errors, "errors": errors}


@app.post("/analyze")
async def analyze(image: UploadFile = File(...)):
    data = await image.read()
    if not (data.startswith(b"\xff\xd8\xff") or data.startswith(b"\x89PNG")):
        raise HTTPException(status_code=400, detail="Sadece jpg veya png")
    if len(data) > 10 * 1024 * 1024:
        raise HTTPException(status_code=400, detail="Fotoğraf 10 MB'den büyük")

    # STUB: model henüz bağlı değil, her fotoğrafa aynı örnek pattern döner.
    pattern = Pattern.model_validate_json(SAMPLE.read_text(encoding="utf-8"))
    return {
        "stub": True,
        "pattern": pattern,
        "errors": check_pattern(pattern),
    
    }
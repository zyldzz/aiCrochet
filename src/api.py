import hashlib
import hmac
import os
import secrets
import sqlite3
from pathlib import Path
import json
import urllib.request

from fastapi import Depends, FastAPI, File, HTTPException, UploadFile
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from pydantic import BaseModel, Field

from schemas.pattern import Pattern
from src.validate import check_pattern, parse_model_output
app = FastAPI(title="StitchPal API")

SAMPLE = Path(__file__).parent.parent / "examples" / "circle_basic.json"
DB = Path(__file__).parent.parent / "stitchpal.db"


def db():
    con = sqlite3.connect(DB)
    con.execute(
        "CREATE TABLE IF NOT EXISTS users ("
        "id INTEGER PRIMARY KEY, name TEXT NOT NULL, "
        "email TEXT UNIQUE NOT NULL, salt BLOB NOT NULL, hash BLOB NOT NULL)"
    )
    con.execute(
        "CREATE TABLE IF NOT EXISTS tokens ("
        "token TEXT PRIMARY KEY, user_id INTEGER NOT NULL)"
    )
    return con


def hash_password(password, salt):
    return hashlib.scrypt(password.encode(), salt=salt, n=2**14, r=8, p=1)


class RegisterBody(BaseModel):
    name: str = Field(min_length=1)
    email: str
    password: str = Field(min_length=6) 
class LoginBody(BaseModel):
    email: str
    password: str
bearer = HTTPBearer(auto_error=False)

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
    url = os.environ.get("MODEL_URL")
    if url:
        req = urllib.request.Request(url + "/predict", data=data, method="POST")
        try:
            with urllib.request.urlopen(req, timeout=120) as r:
                text = json.loads(r.read())["text"]
        except Exception:
            raise HTTPException(status_code=502, detail="Model sunucusuna ulaşılamadı.")
        raw, repaired = parse_model_output(text)
        try:
            pattern = Pattern.model_validate(raw)
        except Exception:
            raise HTTPException(status_code=422, detail="Model geçerli bir pattern üretemedi.")
        return {
            "stub": False,
            "repaired": repaired,
            "pattern": pattern,
            "errors": check_pattern(pattern),
        }
    # STUB: model henüz bağlı değil, her fotoğrafa aynı örnek pattern döner.
    pattern = Pattern.model_validate_json(SAMPLE.read_text(encoding="utf-8"))
    return {
        "stub": True,
        "pattern": pattern,
        "errors": check_pattern(pattern),    
    }

@app.post("/register", status_code=201)
def register(body: RegisterBody):
    salt = os.urandom(16)
    con = db()
    try:
        con.execute(
            "INSERT INTO users (name, email, salt, hash) VALUES (?, ?, ?, ?)",
            (
                body.name.strip(),
                body.email.strip().lower(),
                salt,
                hash_password(body.password, salt),
            ),
        )
        con.commit()
    except sqlite3.IntegrityError:
        raise HTTPException(status_code=409, detail="Bu e-posta zaten kayıtlı.")
    finally:
        con.close()
    return {"ok": True}

@app.post("/login")
def login(body: LoginBody):
    con = db()
    try:
        row = con.execute(
            "SELECT id, name, salt, hash FROM users WHERE email = ?",
            (body.email.strip().lower(),),
        ).fetchone()
        if row is None or not hmac.compare_digest(
            row[3], hash_password(body.password, row[2])
        ):
            raise HTTPException(status_code=401, detail="Eposta veya şifre hatalı")
        token = secrets.token_urlsafe(32)
        con.execute("INSERT INTO tokens (token, user_id) VALUES (?, ?)", (token, row[0]))
        con.commit()
        return {"token": token, "name": row[1]}
    finally:
        con.close()


@app.get("/me")
def me(cred: HTTPAuthorizationCredentials = Depends(bearer)):
    token = cred.credentials if cred else ""
    con = db()
    try:
        row = con.execute(
            "SELECT users.name, users.email FROM tokens "
            "JOIN users ON users.id = tokens.user_id WHERE tokens.token = ?",
            (token,),
        ).fetchone()
    finally:
        con.close()
    if row is None:
        raise HTTPException(status_code=401, detail="Giriş gerekli")
    return {"name": row[0], "email": row[1]}
import asyncio
import io
import json

import pytest
from fastapi import HTTPException, UploadFile
from fastapi.security import HTTPAuthorizationCredentials

from src import api

PHOTO = b"\xff\xd8\xff test"


@pytest.fixture
def users(tmp_path, monkeypatch):
    monkeypatch.setattr(api, "DB", tmp_path / "test.db")
    ids = []
    for name in ("a", "b"):
        email = f"{name}@example.com"
        api.register(api.RegisterBody(name=name, email=email, password="deneme1"))
        token = api.login(api.LoginBody(email=email, password="deneme1"))["token"]
        cred = HTTPAuthorizationCredentials(scheme="Bearer", credentials=token)
        ids.append(api.current_user(cred))
    return ids


def save(user, photo=PHOTO, analysis=None):
    if analysis is None:
        pattern = json.loads(api.SAMPLE.read_text(encoding="utf-8"))
        analysis = json.dumps({"stub": False, "errors": ["uyarı"], "pattern": pattern})
    image = UploadFile(io.BytesIO(photo))
    return asyncio.run(api.save_analysis(image, analysis, user))["id"]


def test_library_belongs_to_account(users):
    a, b = users
    first, second = save(a), save(a)
    api.like("circle01", a)
    api.like("circle01", a)
    api.set_progress(first, api.ProgressBody(done=1), a)
    api.set_progress(first, api.ProgressBody(done=2), a)

    mine = api.library(a)
    assert [s["id"] for s in mine["saved"]] == [second, first]
    assert mine["saved"][0]["errors"] == ["uyarı"]
    assert mine["liked"] == ["circle01"]
    assert mine["progress"] == {first: 2}
    assert api.saved_photo(first, a).body == PHOTO

    assert api.library(b) == {
        "saved": [],
        "liked": [],
        "progress": {},
        "is_admin": False,
        "samples": [],
    }
    with pytest.raises(HTTPException) as e:
        api.saved_photo(first, b)
    assert e.value.status_code == 404
    api.delete_saved(first, b)
    assert len(api.library(a)["saved"]) == 2

    api.delete_saved(first, a)
    api.unlike("circle01", a)
    mine = api.library(a)
    assert [s["id"] for s in mine["saved"]] == [second]
    assert mine["liked"] == [] and mine["progress"] == {}


def test_login_required(users):
    for cred in (None, HTTPAuthorizationCredentials(scheme="Bearer", credentials="x")):
        with pytest.raises(HTTPException) as e:
            api.current_user(cred)
        assert e.value.status_code == 401


def test_bad_input_rejected(users):
    with pytest.raises(HTTPException) as e:
        save(users[0], photo=b"GIF89a")
    assert e.value.status_code == 400
    with pytest.raises(HTTPException) as e:
        save(users[0], analysis='{"pattern": {}}')
    assert e.value.status_code == 422
    assert api.library(users[0])["saved"] == []

import asyncio
import io
import json

import pytest
from fastapi import HTTPException, UploadFile

from src import api
from src.admin import set_admin
from src.rows import parse_rows
from src.validate import check_pattern

PHOTO = b"\xff\xd8\xff test"


def call(method, path, body=None, headers=None):
    """Sunucu açmadan uygulamaya istek atar; (durum kodu, cevap) döner."""
    sent = []

    async def receive():
        return {"type": "http.request", "body": json.dumps(body).encode()}

    async def send(message):
        sent.append(message)

    headers = {"content-type": "application/json", **(headers or {})}
    scope = {
        "type": "http",
        "method": method,
        "path": path,
        "query_string": b"",
        "headers": [(k.lower().encode(), v.encode()) for k, v in headers.items()],
    }
    asyncio.run(api.app(scope, receive, send))
    data = b"".join(m.get("body", b"") for m in sent)
    return sent[0]["status"], json.loads(data)


@pytest.fixture(autouse=True)
def database(tmp_path, monkeypatch):
    monkeypatch.setattr(api, "DB", tmp_path / "test.db")


def sign_in(name):
    body = {"name": name, "email": f"{name}@example.com", "password": "deneme1"}
    call("POST", "/register", body)
    token = call("POST", "/login", body)[1]["token"]
    return {"Authorization": f"Bearer {token}"}


def read(name="Papatya", shape="circle", start="magic_ring", rows="6 sc\n6 inc", photo=None):
    image = UploadFile(io.BytesIO(photo)) if photo else None
    return asyncio.run(api.read_sample(name, shape, start, rows, image))


def test_rows_are_parsed():
    rows = parse_rows(
        "6 sc\n\nSıra 2: 6 INC [12]\n(1 sc, 1 inc) x6\n4. (2 Tek Tığ + Artış) * 6"
    )
    assert [(r.no, r.repeat, r.total) for r in rows] == [
        (1, 1, 6), (2, 1, 12), (3, 6, 18), (4, 6, 24)
    ]
    assert [(g.type, g.count) for g in rows[3].stitches] == [("sc", 2), ("inc", 1)]
    assert check_pattern(api.Pattern(shape="circle", colors=[], rows=rows)) == []


@pytest.mark.parametrize(
    "line", ["6 xyz", "(1 sc, 1 inc)", "(1 sc x6", "0 sc", "(1 sc) x0", "6", "sc,", "[6]"]
)
def test_unreadable_row_is_named(line):
    with pytest.raises(ValueError, match="Sıra 2"):
        parse_rows("6 sc\n" + line)


@pytest.mark.parametrize(
    "bad, message",
    [
        ({"name": " "}, "adı"),
        ({"rows": " \n"}, "En az"),
        ({"rows": "6 sc\n5 inc"}, "tüketiyor"),
        ({"rows": "6 sc [7]"}, "total"),
        ({"rows": "6 sc\n3: 6 inc"}, "numarası"),
        ({"shape": "üçgen"}, "Şekil"),
        ({"photo": b"GIF89a"}, "jpg"),
    ],
)
def test_bad_sample_rejected(bad, message):
    with pytest.raises(HTTPException) as e:
        read(**bad)
    assert message in e.value.detail


def test_sample_is_shown_to_everyone_until_deleted():
    admin, user = sign_in("a"), sign_in("b")
    assert set_admin("A@example.com")
    assert not set_admin("yok@example.com")
    made = api.add_sample(1, read(photo=PHOTO))
    id = made["id"]
    assert call("GET", "/library", headers=admin)[1]["is_admin"]
    assert not call("GET", "/library", headers=user)[1]["is_admin"]
    for headers, status in ((user, 403), ({}, 401)):
        assert call("POST", "/samples", headers=headers)[0] == status
        assert call("PUT", f"/samples/{id}", headers=headers)[0] == status
        assert call("DELETE", f"/samples/{id}", headers=headers)[0] == status
    assert call("GET", f"/samples/{id}/photo", headers={})[0] == 401

    api.set_progress(id, api.ProgressBody(done=1), 2)
    api.like(id, 2)
    library = call("GET", "/library", headers=user)[1]
    assert library["samples"] == [made]
    assert made["pattern"]["rows"][1]["total"] == 12
    assert api.sample_photo(id, 2).body == PHOTO

    edited = api.edit_sample(id, 1, read(name="Yeni ad"))
    assert edited["name"] == "Yeni ad" and edited["photo_id"] == made["photo_id"]
    assert api.sample_photo(id, 2).body == PHOTO
    assert api.edit_sample(id, 1, read(photo=PHOTO))["photo_id"] != made["photo_id"]
    with pytest.raises(HTTPException):
        api.edit_sample("yok", 1, read())

    assert call("DELETE", "/samples/circle01", headers=admin)[0] == 200
    assert call("GET", "/library", headers=user)[1]["liked"] == [id]
    assert call("DELETE", f"/samples/{id}", headers=admin)[0] == 200
    library = call("GET", "/library", headers=user)[1]
    assert library["samples"] == library["liked"] == [] and library["progress"] == {}
    set_admin("a@example.com", allowed=False)
    assert call("DELETE", f"/samples/{id}", headers=admin)[0] == 403

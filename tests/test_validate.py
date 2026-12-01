from pathlib import Path

from schemas.pattern import Pattern
from src.validate import check_pattern

EXAMPLES = Path(__file__).parent.parent / "examples"


def load(name):
    return Pattern.model_validate_json((EXAMPLES / name).read_text(encoding="utf-8"))


def make(rows):
    return Pattern(shape="circle", colors=["red"], rows=rows)


def test_dogru_ornekler_hatasiz():
    for name in ["circle_basic.json", "circle_repeat.json", "square_flat.json"]:
        assert check_pattern(load(name)) == []


def test_yanlis_total_yakalanir():
    errors = check_pattern(load("bad_count.json"))
    assert len(errors) == 1
    assert "hesaplanan 18" in errors[0]


def test_yanlis_tuketim_yakalanir():
    errors = check_pattern(load("bad_consume.json"))
    assert len(errors) == 1
    assert "15 stitch tüketiyor" in errors[0]


def test_sira_numarasi_atlamasi_yakalanir():
    p = make([
        {"no": 1, "stitches": [{"type": "sc", "count": 6}]},
        {"no": 3, "stitches": [{"type": "sc", "count": 6}]},
    ])
    errors = check_pattern(p)
    assert len(errors) == 1
    assert "Sıra numarası 2 olmalı" in errors[0]


def test_dec_sirasi_dogru():
    # 12 sc -> [dec] x 6 : 12 tüketir, 6 üretir
    p = make([
        {"no": 1, "stitches": [{"type": "sc", "count": 12}]},
        {"no": 2, "stitches": [{"type": "dec", "count": 1}], "repeat": 6},
    ])
    assert check_pattern(p) == []


def test_dec_sirasi_fazla_tuketim_yakalanir():
    # önceki sıra 6 üretti ama [dec] x 6 12 tüketmeye çalışıyor
    p = make([
        {"no": 1, "stitches": [{"type": "sc", "count": 12}]},
        {"no": 2, "stitches": [{"type": "dec", "count": 1}], "repeat": 6},
        {"no": 3, "stitches": [{"type": "dec", "count": 1}], "repeat": 6},
    ])
    errors = check_pattern(p)
    assert len(errors) == 1
    assert "Sıra 3" in errors[0]
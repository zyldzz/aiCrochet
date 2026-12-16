from src.validate import parse_model_output

GOOD = '{"shape": "circle", "colors": ["red"], "rows": [{"no": 1, "stitches": [{"type": "sc", "count": 6}], "total": 6}]}'


def test_plain_json():
    data, repaired = parse_model_output(GOOD)
    assert data["shape"] == "circle" and not repaired


def test_fenced_and_extra_text():
    data, repaired = parse_model_output("Işte sonuç:\n```json\n" + GOOD + "\n```\nBitti.")
    assert data["colors"] == ["red"] and not repaired


def test_truncated_keeps_complete_rows():
    text = (
        '{"shape": "circle", "colors": ["red"], "rows": ['
        '{"no": 1, "stitches": [{"type": "sc", "count": 6}], "total": 6}, '
        '{"no": 2, "stitches": [{"type": "inc", "count": 6}], "total": 12}, '
        '{"no": 3, "stitches": [{"type": "sc", "co'
    )
    data, repaired = parse_model_output(text)
    assert repaired
    assert [r["no"] for r in data["rows"]] == [1, 2]


def test_braces_inside_strings_ignored():
    text = '{"shape": "circle", "notes": "bir } ve ] var", "rows": [{"no": 1, "stitches": [], "total": 0}, {"no": 2'
    data, repaired = parse_model_output(text)
    assert repaired and data["notes"] == "bir } ve ] var" and len(data["rows"]) == 1


def test_garbage():
    assert parse_model_output("JSON yok burada") == (None, False)
    assert parse_model_output("") == (None, False)
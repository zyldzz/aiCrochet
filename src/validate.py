import sys
from pathlib import Path

from schemas.pattern import Pattern
# Bir stitch bu sıraya kaç stitch üretir (docs/stitches.md)
PRODUCES = {"ch": 1, "sc": 1, "hdc": 1, "dc": 1, "tr": 1, "inc": 2, "dec": 1}
# Bir stitch önceki sıradan kaç stitch tüketir
CONSUMES = {"ch": 0, "sc": 1, "hdc": 1, "dc": 1, "tr": 1, "inc": 1, "dec": 2}


def row_produces(row):
    return sum(PRODUCES[g.type] * g.count for g in row.stitches) * row.repeat

def row_consumes(row):
    return sum(CONSUMES[g.type] * g.count for g in row.stitches) * row.repeat

def check_pattern(p):
    errors = []
    prev = None  # önceki sıranın ürettiği stitch sayısı
    for i, row in enumerate(p.rows, start=1):
        if row.no != i:
            errors.append(f"Sıra numarası {i} olmalı, {row.no} yazılmış")
        if row.total is not None and row.total != row_produces(row):
            errors.append(
                f"Sıra {row.no}: total {row.total} yazılmış, hesaplanan {row_produces(row)}"
            )
        if prev is not None and row_consumes(row) != prev:
            errors.append(
                f"Sıra {row.no}: {row_consumes(row)} stitch tüketiyor ama önceki sıra {prev} üretti"
            )
        prev = row_produces(row)
    return errors

def validate_dir(folder):
    ok, bad = 0, 0
    for f in sorted(Path(folder).glob("*.json")):
        try:
            p = Pattern.model_validate_json(f.read_text(encoding="utf-8"))
            if p.image:
                if not p.piece_id or not p.photo_quality:
                    raise ValueError("image varsa piece_id ve photo_quality zorunlu")
                if not (Path(folder).parent / "images" / p.image).exists():
                    raise ValueError(f"fotoğraf bulunamadı: {p.image}")
            errors = check_pattern(p)
            if errors:
                raise ValueError("; ".join(errors))
            ok += 1
        except Exception as e:
            bad += 1
            print(f"HATA {f.name}: {e}")
    print(f"{ok} geçerli, {bad} hatalı")


if __name__ == "__main__":
    validate_dir(sys.argv[1] if len(sys.argv) > 1 else "examples")
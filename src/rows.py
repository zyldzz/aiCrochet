"""Elle yazılan sıraları pattern sıralarına çevirir.

Her satır bir sıradır; uygulamada görünen yazımla aynıdır:
    6 sc
    6 inc
    (1 sc, 1 inc) x6
Baştaki "Sıra 3:" ve sondaki "[18]" yazılmayabilir.
"""

import re

from schemas.pattern import Row, StitchGroup
from src.validate import PRODUCES, row_produces

# docs/stitches.md içindeki Türkçe adlar
NAMES = {
    "zincir": "ch",
    "tek tığ": "sc",
    "yarım direk": "hdc",
    "direk": "dc",
    "çift dolamalı direk": "tr",
    "artış": "inc",
    "azaltma": "dec",
}
LINE = re.compile(
    r"(?:(?:sıra\s*)?(?P<no>\d+)\s*[:.]\s*)?"
    r"(?:\((?P<group>[^()]+)\)\s*[x*]\s*(?P<repeat>\d{1,4})|(?P<plain>[^()\[\]]+?))"
    r"\s*(?:\[(?P<total>\d{1,6})\])?"
)
STITCH = re.compile(r"(?:(\d{1,4})\s*)?(\D+)")


def parse_rows(text):
    """Anlaşılmayan satırda, satırı gösteren ValueError fırlatır."""
    rows = []
    for line in text.splitlines():
        line = line.strip()
        if not line:
            continue
        no = len(rows) + 1
        error = ValueError(f'Sıra {no} anlaşılamadı: "{line}"')
        # Türkçe küçük harf; "INC" böylece "ınc" olur, aşağıda düzeltilir.
        m = LINE.fullmatch(line.replace("İ", "i").replace("I", "ı").lower())
        if m is None:
            raise error
        stitches = []
        for part in re.split(r"[,+]", m["group"] or m["plain"]):
            s = STITCH.fullmatch(part.strip())
            name = s[2].strip() if s else ""
            type = NAMES.get(name, name.replace("ı", "i"))
            count = int(s[1] or 1) if s else 0
            if type not in PRODUCES or count < 1:
                raise error
            stitches.append(StitchGroup(type=type, count=count))
        repeat = int(m["repeat"] or 1)
        if repeat < 1:
            raise error
        row = Row(no=int(m["no"] or no), stitches=stitches, repeat=repeat)
        row.total = int(m["total"]) if m["total"] else row_produces(row)
        rows.append(row)
    return rows

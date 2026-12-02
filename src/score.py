import json, sys
from pathlib import Path
from schemas.pattern import Pattern
from src.validate import check_pattern, row_produces

res = json.load(open(sys.argv[1], encoding="utf-8"))
labels_dir = Path(sys.argv[2])

def stypes(p): return {g.type for r in p.rows for g in r.stitches}

n = len(res)
m = dict(json_ok=0, schema_ok=0, shape=0, color=0, start=0, stitch_set=0, row_count=0, rule_ok=0)
rows_hit = rows_tot = 0
print(f"{'foto':16} {'şekil':6} {'renk':14} {'başl.':6} {'tür':6} {'sıra':10} {'sıra-total'}")
for name, r in sorted(res.items()):
    lab = Pattern.model_validate_json((labels_dir / name.replace(".jpg", ".json")).read_text(encoding="utf-8"))
    j = r["json"]
    if j is None:
        print(name, "JSON HATALI"); rows_tot += len(lab.rows); continue
    m["json_ok"] += 1
    try:
        p = Pattern.model_validate(j); m["schema_ok"] += 1
    except Exception as e:
        print(name, "ŞEMA HATALI", e); rows_tot += len(lab.rows); continue
    ok_shape = p.shape == lab.shape
    ok_color = bool(p.colors) and p.colors[0] == lab.colors[0]
    ok_start = p.start == lab.start
    ok_set = stypes(p) == stypes(lab)
    ok_rc = len(p.rows) == len(lab.rows)
    m["shape"] += ok_shape; m["color"] += ok_color; m["start"] += ok_start
    m["stitch_set"] += ok_set; m["row_count"] += ok_rc
    m["rule_ok"] += (check_pattern(p) == [])
    hit = sum(1 for i, lr in enumerate(lab.rows) if i < len(p.rows) and row_produces(p.rows[i]) == row_produces(lr))
    rows_hit += hit; rows_tot += len(lab.rows)
    f = lambda b: "✓" if b else "✗"
    print(f"{name:16} {f(ok_shape):6} {(p.colors[0] if p.colors else '-')+'/'+lab.colors[0]:14} {f(ok_start):6} {f(ok_set):6} {len(p.rows)}/{len(lab.rows):<8} {hit}/{len(lab.rows)}")
print()
for k, v in m.items(): print(f"{k:12} {v}/{n}  ({100*v/n:.0f}%)")
print(f"{'sıra-total':12} {rows_hit}/{rows_tot}  ({100*rows_hit/rows_tot:.0f}%)")
print("ortalama süre:", round(sum(r['seconds'] for r in res.values())/n, 1), "sn")
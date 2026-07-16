from pathlib import Path
import re, csv

src = Path("data_raw/rgph5_repertoire_localites_2023.txt")
out = Path("data_processed/census_geography_population_2023.csv")
rows = []
page = None
region = None
circle = None
for raw in src.read_text(encoding="utf-8", errors="ignore").splitlines():
    mpage = re.match(r"===PAGE (\d+)===", raw)
    if mpage: page = int(mpage.group(1)); continue
    kind_match = re.match(r"^\s*(R[ÉE]GION DE|DISTRICT DE|CERC\.|COM\.|ARRONDISSEMENT)\s+(.+?)\s+(\d.*)$", raw)
    if not kind_match: continue
    kind, name, tail = kind_match.groups(); name = re.sub(r"\s+", " ", name).strip()
    tokens = tail.split(); rm_idx = next((i for i,t in enumerate(tokens) if "," in t), len(tokens))
    pop_tokens = tokens[:rm_idx]
    if len(pop_tokens) < 3: continue
    vals = None
    for i in range(1, len(pop_tokens)-1):
        for j in range(i+1, len(pop_tokens)):
            a = int("".join(pop_tokens[:i])); b = int("".join(pop_tokens[i:j])); c = int("".join(pop_tokens[j:]))
            if abs(a + b - c) <= 1: vals = (a,b,c); break
        if vals: break
    if not vals: continue
    male, female, total = vals
    if kind.startswith("R") or kind.startswith("DISTRICT"):
        level = "region" if kind.startswith("R") else "district"
        region = name.title() if level == "region" else "District de Bamako"
        circle = None
    elif kind.startswith("CERC"):
        level = "cercle"; circle = name.title()
    elif kind.startswith("COM"):
        level = "commune"
    else:
        level = "arrondissement"; circle = name.title()
    geography = name.title()
    rows.append(dict(level=level, geography=geography, parent_region=region or "", parent_circle=circle or "", population=total, male=male, female=female, census_year=2023, source_pdf="repvila-rgph5_rgph.pdf", source_page=page, extraction_method="pdftotext + regex; contrôles de totaux requis", validation_status="EXTRACTED_REVIEW_REQUIRED"))

dedup = {}
for row in rows: dedup[(row["level"], row["geography"], row["parent_region"], row["parent_circle"])] = row
with out.open("w", newline="", encoding="utf-8") as f:
    w = csv.DictWriter(f, fieldnames=list(next(iter(dedup.values())).keys())); w.writeheader(); w.writerows(dedup.values())
print(f"wrote {len(dedup)} rows to {out}")

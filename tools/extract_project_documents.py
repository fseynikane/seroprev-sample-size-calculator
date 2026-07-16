from pathlib import Path
from docx import Document
import json, sys

def extract_docx(path: Path):
    doc = Document(path)
    blocks = []
    for i, p in enumerate(doc.paragraphs, 1):
        text = " ".join(p.text.split())
        if text:
            blocks.append({"type": "paragraph", "index": i, "style": p.style.name if p.style else "", "text": text})
    for ti, table in enumerate(doc.tables, 1):
        rows = []
        for row in table.rows:
            vals = [" ".join(cell.text.split()) for cell in row.cells]
            if any(vals): rows.append(vals)
        if rows: blocks.append({"type": "table", "index": ti, "rows": rows})
    return {"source": str(path), "blocks": blocks}

if __name__ == "__main__":
    source = Path(sys.argv[1])
    target = Path(sys.argv[2])
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(json.dumps(extract_docx(source), ensure_ascii=False, indent=2), encoding="utf-8")

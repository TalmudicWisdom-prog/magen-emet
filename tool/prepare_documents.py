"""Build reading copies and a per-page search index from the approved PDFs.

Run from the project root with Python 3, PyMuPDF and Pillow (WebP enabled).
The original PDFs are the authority for text, links and page layout.
"""
import hashlib
import json
from pathlib import Path
import re

import fitz
from PIL import Image

assets = Path("assets")
catalog = json.loads((assets / "content/documents.json").read_text())
pages = assets / "pages"
pages.mkdir(exist_ok=True)
index = {}
for doc in catalog:
    key = doc["id"]
    pdf = assets / "papers" / doc["file"]
    if hashlib.sha256(pdf.read_bytes()).hexdigest() != doc["sha256"]:
        raise ValueError(f"Check edition and permissions before updating {key}")
    with fitz.open(pdf) as source:
        assert len(source) == doc["pages"]
        index[key] = []
        for page in source:
            # Use PDF drawing order to avoid interleaving columns in comparisons.
            text = re.sub(r'[\s\x00]+', ' ', page.get_text()).strip()
            index[key].append(text)
            scale = 1360 / page.rect.width
            pix = page.get_pixmap(matrix=fitz.Matrix(scale, scale), alpha=False)
            image = Image.frombytes("RGB", (pix.width, pix.height), pix.samples)
            image.save(pages / f"{key}-{page.number + 1}.webp",
                       "WEBP", quality=80, method=3)
        print(key, len(source), flush=True)
(assets / "content/page_text.json").write_text(
    json.dumps(index, ensure_ascii=False, indent=2) + "\n"
)

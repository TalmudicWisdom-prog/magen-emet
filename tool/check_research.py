"""Check the native comparison records against the owner-supplied PDF editions.

Run from the repository root with Python 3 and PyMuPDF. These checks establish
transcription and location, not the historical validity of a source argument.
"""
import hashlib
import json
from pathlib import Path
import re

import fitz


def compact(text):
    return re.sub(r'[\s\x00]+', ' ', text).strip()


def load(name):
    return json.loads(Path("assets/content", name + ".json").read_text())


package = load("starter")["packages"][0]
entries = {row["id"]: row for row in package["entries"]}
entities = {row["id"]: row for row in package["entities"]}
assert len(entries) == len(package["entries"])
assert len(entities) == len(package["entities"])
assert all(row["kind"] != "Demonstration" for row in entries.values())
totals = {"nt": 100, "hebrew": 51, "prophecy": 58}
for doc in load("documents"):
    key = doc["id"]
    source = Path("assets/papers", doc["file"])
    assert hashlib.sha256(source.read_bytes()).hexdigest() == doc["sha256"], key
    assert all(i in entries and 1 <= p <= doc["pages"] for i, p in doc["links"].items())
    if key not in totals:
        continue
    assert len(doc["sections"]) == totals[key]
    with fitz.open(source) as pdf:
        for n, section in enumerate(doc["sections"], 1):
            record = f"{key}.{n:03}"
            page = section["page"]
            assert doc["links"][record] == page, record
            original = pdf[page - 1]
            page_text = compact(original.get_text())
            refs = [r["entity"] for r in entries[record]["refs"]]
            assert f"citation.{key}.p{page}" in refs, record
            columns = [entities[i] for i in refs if "Panel" in entities[i]["fields"]]
            assert len(columns) == 2, record
            for i, item in enumerate(columns):
                fields = item["fields"]
                assert fields["Panel"] == "AB"[i]
                assert item["title"] in section["title"], record
                quote = fields["English translation"]
                assert f"{item['title']} {quote}" in page_text, record
                # Independently check the heading's side of the two-column page.
                assert any(
                    compact(block[4]) == item["title"] and
                    (block[0] > original.rect.width / 2) == bool(i)
                    for block in original.get_text("blocks")
                ), record
                if key == "nt" and n <= 4:
                    book = ("mat01", "luk03")[i]
                    verse = entities[f"verse.kjv.{book}.{fields['Verse']}"]
                    assert quote == verse["fields"]["English translation"], record
            if key == "hebrew":
                word = entities["word." + record]["fields"]
                assert word["Transliteration"] in page_text, record
                assert word["Original word"].replace(" / ", " ") in page_text, record
    print(f"{key} — {totals[key]} pairs matched")

print("Native entries grouped by module, excluding original document cards")
for module in load("modules"):
    primary = 0
    included = set()
    missing = []
    for cat in module["categories"]:
        found = False
        for record, row in entries.items():
            if record.startswith("document."):
                continue
            if row["category"] == cat["id"]:
                primary += 1
            if cat["id"] in [row["category"], *row.get("also", [])]:
                found = True
                included.add(record)
        if not found:
            missing.append(cat["title"])
    print(module["id"], primary, len(included), ", ".join(missing))

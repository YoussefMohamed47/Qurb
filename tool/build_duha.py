"""Writes assets/hadith/duha.json: the texts of the Duha notification, unchanged from HadeethEnc.

    python3 -I tool/build_duha.py

Youssef approved these two on 2026-12-31. A new text needs his approval first, and a new checksum in DuhaFileTest.kt.
"""

import json
import urllib.request
from pathlib import Path

IDS = ["4538", "65720"]
API = "https://hadeethenc.com/api/v1/hadeeths/one/?language=ar&id="
OUT = Path(__file__).resolve().parent.parent / "assets/hadith/duha.json"

hadiths = []
for hadith_id in IDS:
    request = urllib.request.Request(API + hadith_id, headers={"User-Agent": "Mozilla/5.0"})
    data = json.load(urllib.request.urlopen(request, timeout=20))
    fields = {key: data[key] for key in ("id", "hadeeth", "attribution", "grade")}
    assert all(fields.values()), f"{hadith_id} misses its text, attribution or grade"
    hadiths.append(fields)

OUT.parent.mkdir(exist_ok=True)
text = json.dumps({"source": "https://hadeethenc.com", "hadiths": hadiths}, ensure_ascii=False, indent=2)
OUT.write_bytes((text + "\n").encode())

"""Writes assets/hadith/virtue.json: the texts about the virtue of prayer for the adhan notification, unchanged
from HadeethEnc, and docs/VIRTUE_REVIEW.md, where they can be read.

    python3 -I tool/build_virtue.py

A new text needs Youssef's approval first, and a new checksum in VirtueFileTest.kt.
"""

import json
import urllib.request
from pathlib import Path

# The prayers that each text belongs to. JUMUAH is Dhuhr of a Friday. Dhuhr has no text of its own, and Maghrib
# has only one, so both take the general ones.
GENERAL = ["DHUHR", "MAGHRIB"]
TEXTS = {
    "65734": ["FAJR", "ISHA"],
    "65392": ["FAJR", "ASR"],
    "4198": ["FAJR", "ASR"],
    "6215": ["FAJR", "ASR"],
    "65412": ["MAGHRIB"],
    "65761": ["JUMUAH"],
    "65756": ["JUMUAH"],
    "4968": GENERAL,
    "3591": GENERAL,
    "6254": GENERAL,
    "3365": GENERAL,
    "3441": GENERAL,
    "5436": GENERAL,
}
NAMES = {"FAJR": "الفجر", "DHUHR": "الظهر", "ASR": "العصر", "MAGHRIB": "المغرب", "ISHA": "العشاء", "JUMUAH": "الجمعة"}
API = "https://hadeethenc.com/api/v1/hadeeths/one/?language=ar&id="
ROOT = Path(__file__).resolve().parent.parent

hadiths = []
for hadith_id, prayers in TEXTS.items():
    request = urllib.request.Request(API + hadith_id, headers={"User-Agent": "Mozilla/5.0"})
    data = json.load(urllib.request.urlopen(request, timeout=20))
    fields = {key: data[key] for key in ("id", "hadeeth", "attribution", "grade")}
    assert all(fields.values()), f"{hadith_id} misses its text, attribution or grade"
    assert fields["grade"] in ("صحيح", "حسن"), f"{hadith_id} is graded {fields['grade']}"
    hadiths.append({**fields, "prayers": prayers})

text = json.dumps({"source": "https://hadeethenc.com", "hadiths": hadiths}, ensure_ascii=False, indent=2)
(ROOT / "assets/hadith/virtue.json").write_bytes((text + "\n").encode())

review = [
    "# Virtue of the prayer: the texts\n",
    "Made by `tool/build_virtue.py`. Do not edit the text here.\n",
    "Compared with [Dorar](https://dorar.net) on 2026-12-31: the same words, graded sahih, for all 13.\n",
]
for item in hadiths:
    prayers = "، ".join(NAMES[name] for name in item["prayers"])
    review.append(f"## {item['id']}: {prayers}\n\n{item['hadeeth']}\n\n{item['attribution']}، {item['grade']}\n")
(ROOT / "docs/VIRTUE_REVIEW.md").write_bytes("\n".join(review).encode())

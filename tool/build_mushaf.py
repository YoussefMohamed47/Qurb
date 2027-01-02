"""Writes the files of the Mushaf page into assets/mushaf/: pages.json and one font for each page.

    python3 -I tool/build_mushaf.py <qpc-v2.db.zip> <qpc-v2-15-lines.db.zip> <QPC V2 Font.ttf.bz2> <quran-data-hafs-3.0.zip>

The first three come from qul.tarteel.ai (a free account), the last from qurancomplex.gov.sa. None of them, and nothing this script
writes, is in git: their terms for publishing are not settled. See docs/PHASE_4_PLAN.md.

It stops with an error when a file is not the one that was checked, or when the pages do not agree with the official text:
every ayah once and in order, on its official page, with its words, and every sign in the font of its page.
"""

import hashlib
import json
import re
import sqlite3
import struct
import sys
import tempfile
import zipfile
from pathlib import Path
from xml.etree import ElementTree

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets/mushaf"
CHECKSUMS = [
    "a766a033cad47b36f00f493f5f0541d5f07e1336857eaa6feba92465af3f68bb",
    "697cbc7f16db1f56b6d95c4d11a9eea074ad4759babd2d75abcad5738e2fdf96",
    "9ead3836904f22324b5805c079c2911e13f384f2ca820254a36b8a22c28de555",
    "6d4b6b2b6a290bda1d8e3179bc6aab7d49f6faedd3f2d31f7d589d5e6e99f8f4",
]
PAGES = 604
# Divided into words in another way than the official text: one sign more in the first, one less in the second.
WORDS_MORE = {(15, 7): 1, (37, 130): -1}
SIGNS = re.compile("[\u06d6-\u06db\u06de\u06e9]+")


def check(condition, message):
    if not condition:
        sys.exit(f"Stopped: {message}")


def query(archive, sql):
    """Runs [sql] on the one database inside [archive]."""
    with tempfile.TemporaryDirectory() as folder, zipfile.ZipFile(archive) as file:
        database = sqlite3.connect(file.extract(file.namelist()[0], folder))
        try:
            return database.execute(sql).fetchall()
        finally:
            database.close()


def characters(font):
    """The characters that a TrueType font can draw, from its cmap table."""
    tables = {}
    for index in range(struct.unpack(">H", font[4:6])[0]):
        name, _, offset, _ = struct.unpack(">4sIII", font[12 + 16 * index : 28 + 16 * index])
        tables[name] = offset
    cmap, found = tables[b"cmap"], set()
    for index in range(struct.unpack(">H", font[cmap + 2 : cmap + 4])[0]):
        start = cmap + struct.unpack(">I", font[cmap + 8 + 8 * index : cmap + 12 + 8 * index])[0]
        if struct.unpack(">H", font[start : start + 2])[0] != 4:
            continue
        size = struct.unpack(">H", font[start + 6 : start + 8])[0]
        ends = struct.unpack(f">{size // 2}H", font[start + 14 : start + 14 + size])
        starts = struct.unpack(f">{size // 2}H", font[start + 16 + size : start + 16 + 2 * size])
        for first, last in zip(starts, ends):
            found.update(range(first, last + 1))
    return found


def main(paths):
    for path, expected in zip(paths, CHECKSUMS, strict=True):
        check(hashlib.sha256(Path(path).read_bytes()).hexdigest() == expected, f"{path} is not the file that was checked")
    glyphs, layout, fonts, official = paths

    words = query(glyphs, "SELECT id, surah, ayah, text FROM words ORDER BY id")
    lines = query(
        layout,
        "SELECT page_number, line_type, is_centered, first_word_id, last_word_id, surah_number FROM pages ORDER BY page_number, line_number",
    )
    with zipfile.ZipFile(official) as file:
        name = next(name for name in file.namelist() if name.endswith(".json"))
        ayat = json.loads(file.read(name).decode("utf-8"))

    check([word[0] for word in words] == list(range(1, len(words) + 1)), "a word is missing")
    refs = [(ayah["sura_no"], ayah["aya_no"]) for ayah in ayat]
    check(list(dict.fromkeys((surah, ayah) for _, surah, ayah, _ in words)) == refs, "the ayat are not the official ones in order")
    counts = {}
    for _, surah, ayah, _ in words:
        counts[surah, ayah] = counts.get((surah, ayah), 0) + 1
    for ayah in ayat:
        ref = ayah["sura_no"], ayah["aya_no"]
        parts = ayah["aya_text_unicode"].replace("\u06dd", " \u06dd").split()
        expected = sum(not SIGNS.fullmatch(part) for part in parts) + WORDS_MORE.get(ref, 0)
        check(counts[ref] == expected, f"{ref} has {counts[ref]} words, not {expected}")

    pages, page_of, used, next_word = [[] for _ in range(PAGES)], {}, [set() for _ in range(PAGES)], 1
    for page, kind, centered, first, last, surah in lines:
        if kind == "surah_name":
            pages[page - 1].append({"surah": surah})
        elif kind == "basmallah":
            pages[page - 1].append({"basmala": True})
        else:
            check(first == next_word, f"page {page} skips a word")
            next_word = last + 1
            parts = []
            for _, surah, ayah, text in words[first - 1 : last]:
                page_of.setdefault((surah, ayah), page)
                used[page - 1].update(map(ord, text))
                if not parts or parts[-1][:2] != [surah, ayah]:
                    parts.append([surah, ayah, []])
                parts[-1][2].append(text)
            pages[page - 1].append({"center": bool(centered), "ayat": parts})
    check(next_word == len(words) + 1, "the last words are on no page")
    for ayah in ayat:
        ref = ayah["sura_no"], ayah["aya_no"]
        check(page_of[ref] == ayah["page"], f"{ref} is not on its official page")
    # Every page begins with a new ayah, so the first ayah of a page names the page.
    firsts = [next(line["ayat"][0][:2] for line in page if "ayat" in line) for page in pages]
    for number, (surah, ayah) in enumerate(firsts, start=1):
        check(page_of[surah, ayah] == number, f"page {number} begins inside an ayah")

    types = {
        int(sura.get("index")): sura.get("type")
        for sura in ElementTree.parse(ROOT / "assets/quran/quran-data.xml").iter("sura")
        if sura.get("type")
    }
    surahs = []
    for number in range(1, 115):
        own = [ayah for ayah in ayat if ayah["sura_no"] == number]
        surahs.append(
            {"name": own[0]["sura_name_ar"], "ayat": len(own), "meccan": types[number] == "Meccan", "page": own[0]["page"]}
        )
    juz = []
    for number in range(1, 31):
        start = next(ayah for ayah in ayat if ayah["jozz"] == number)
        juz.append([start["sura_no"], start["aya_no"], start["page"]])

    OUT.mkdir(exist_ok=True)
    with zipfile.ZipFile(fonts) as file:
        by_name = {Path(name).name: name for name in file.namelist()}
        for number in range(1, PAGES + 1):
            font = file.read(by_name[f"p{number}.ttf"])
            check(used[number - 1] <= characters(font), f"the font of page {number} misses a sign")
            (OUT / f"p{number}.ttf").write_bytes(font)
    text = json.dumps({"surahs": surahs, "juz": juz, "pages": pages}, ensure_ascii=False, separators=(",", ":"))
    (OUT / "pages.json").write_text(text, encoding="utf-8", newline="\n")
    print("pages.json", hashlib.sha256((OUT / "pages.json").read_bytes()).hexdigest())


if __name__ == "__main__":
    check(len(sys.argv) == 5, __doc__)
    main(sys.argv[1:])

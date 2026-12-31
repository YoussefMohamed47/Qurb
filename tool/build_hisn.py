#!/usr/bin/env python3
"""Makes assets/adhkar/hisn.json from the pages of https://shamela.ws/book/31307.

Usage: python3 -I tool/build_hisn.py FOLDER
FOLDER holds the pages as 1.html to 151.html. The text is copied as it is: only the page breaks are joined, and
each footnote mark becomes ⟦n⟧, with n counted inside its own dhikr. See docs/PHASE_3_PLAN.md.
"""
import html
import json
import re
import sys
from pathlib import Path

FIRST_PAGE = 12  # The introduction and the virtues of dhikr come before it.
LAST_ID = 151
DIGITS = str.maketrans("٠١٢٣٤٥٦٧٨٩", "0123456789")

# How often the whole dhikr is said, as the book prints beside it. A number that covers only a part of the
# dhikr, or that is told inside a hadith, stays in the text, and the count is 1.
COUNTS = {
    33: 3, 41: 3, 72: 10, 76: 3, 80: 4, 82: 3, 83: 7, 86: 3, 87: 3, 91: 100, 92: 10, 93: 100, 94: 3,
    96: 100, 97: 3, 98: 10, 99: 3, 130: 3, 148: 7,
}

# The Quran inside a dhikr, as [surah, first ayah, last ayah]. "part" means that only a part is said.
LAST_THREE = [[112, 1, 4], [113, 1, 5], [114, 1, 6]]
QURAN = {
    4: [[3, 190, 200]], 50: [[23, 14, 14, "part"]], 70: LAST_THREE, 71: [[2, 255, 255]],
    74: [[3, 159, 159, "part"]], 75: [[2, 255, 255]], 76: LAST_THREE, 99: LAST_THREE,
    100: [[2, 255, 255]], 101: [[2, 285, 286]], 135: [[57, 3, 3]], 206: [[43, 13, 14, "part"]],
    207: [[43, 13, 14, "part"]], 235: [[2, 201, 201, "part"]], 236: [[2, 158, 158, "part"]],
}

SOURCE = re.compile(
    r"برقم|[٠-٩]+/ ?[٠-٩]+|أبو داود|الترمذي|أحمد|النسائي|ابن ماجه|البخاري|الحاكم|ابن السني|الأذكار للنووي|الحسن البصري"
)
SAHIHAYN = re.compile(
    r"(?<!\w)(?:و|رواه |أخرجه )?(?:البخاري|مسلم)(?=[،,.:]| ?[٠-٩]| مع الفتح| برقم| ومسلم| والبخاري|$)"
)
GRADED = re.compile(
    r"(?<!\w)[وف]?(?:صحح|حسن|جود)(?:ه|ها)?(?!\w)(?! بلائه)|(?:إسناد|سند)ه? (?:صحيح|حسن|جيد)|صحيح الإسناد"
)
LISTED = re.compile(r"صحيح (?:سنن )?(?:ال|أبي|ابن)|سلسلة الأحاديث الصحيحة|الأحاديث الصحيحة")
# Al-Bukhari's hadiths without a chain are not held to the condition of his book.
WITHOUT_CHAIN = re.compile(r"معلقا|علقه")
# From the best to the worst.
GRADINGS = ["sahihayn", "graded", "listed", "none"]


def grading(note):
    """What the note says of its hadith, or None if it only explains a word."""
    bare = re.sub("[\u064b-\u0652\u0670]", "", note)
    if not SOURCE.search(bare) and not SAHIHAYN.search(bare):
        return None
    # First: such a note can name Muslim only for his condition, or for another hadith.
    if GRADED.search(bare):
        return "graded"
    if SAHIHAYN.search(bare) and not WITHOUT_CHAIN.search(bare):
        return "sahihayn"
    return "listed" if LISTED.search(bare) else "none"


def number(text):
    return int(text.translate(DIGITS))


def plain(markup):
    return html.unescape(re.sub(r"<[^>]+>", "", re.sub(r"<br ?/?>|</p>", "\n", markup))).strip()


def read_page(path):
    """The page number, its text and its notes. The marks in the text become ⟦page:n⟧."""
    match = re.search(
        r'<div class="nass" data-page-id="\d+" data-page-num="(\d+)">(.*?)</div>',
        path.read_text(encoding="utf-8"), re.S,
    )
    page = int(match[1])
    body, _, below = re.sub(r"<a [^>]*btn_tag.*?</a>", "", match[2], flags=re.S).partition("<hr>")
    notes = []
    for line in filter(None, map(str.strip, plain(below).split("\n"))):
        start = re.match(r"\(([٠-٩]+)\)\s*(.*)", line)
        if start:
            assert number(start[1]) == len(notes) + 1, f"page {page}: note order"
            notes.append(start[2])
        else:
            notes[-1] += " " + line
    seen = 0

    def mark(found):
        nonlocal seen
        if number(found[1]) != seen + 1 or seen == len(notes):
            return found[0]
        seen += 1
        return f"⟦{page}:{seen}⟧"

    # "(٢) ((" at the start of a line numbers a part of the dhikr. It is not a mark.
    text = re.sub(r"(?m)(?<!- )(?!^\([٠-٩]+\) \(\()\(([٠-٩]+)\)", mark, plain(body))
    assert seen == len(notes), f"page {page}: a note has no mark"
    return page, text, notes


def build(folder):
    chapters, adhkar, notes, current = [], [], {}, None
    for index in range(1, LAST_ID + 1):
        page, text, page_notes = read_page(folder / f"{index}.html")
        if page < FIRST_PAGE:
            continue
        notes.update({(page, i + 1): note for i, note in enumerate(page_notes)})
        for position, line in enumerate(filter(None, map(str.strip, text.split("\n")))):
            start = re.match(r"([٠-٩]+) ?- ?(.*)", line)
            if start:
                rest = start[2]
                is_title = "((" not in rest and "{" not in rest and not re.match(r"\([٠-٩]+\)", rest)
                if is_title and number(start[1]) == len(chapters) + 1:
                    current = {"id": len(chapters) + 1, "title": rest, "page": page, "text": "", "adhkar": []}
                    chapters.append(current)
                    continue
                if number(start[1]) == len(adhkar) + 1:
                    current = {"id": len(adhkar) + 1, "page": page, "text": rest}
                    adhkar.append(current)
                    chapters[-1]["adhkar"].append(current)
                    continue
            if current is None:
                continue  # The end of the introduction.
            joins = position == 0 and not re.match(r"\([٠-٩]+\) \(\(", line)
            current["text"] += (" " if joins else "\n") + line

    for entry in chapters + adhkar:
        found = re.findall(r"⟦(\d+):(\d+)⟧", entry["text"])
        for i, (page, mark) in enumerate(found):
            entry["text"] = entry["text"].replace(f"⟦{page}:{mark}⟧", f"⟦{i + 1}⟧", 1)
        entry["text"] = entry["text"].strip()
        entry["notes"] = [notes.pop((int(page), int(mark))) for page, mark in found]
    for dhikr in adhkar:
        # Its place in the chapter, which the screen shows by itself. It stays where it counts parts of one dhikr.
        if not re.search(r"[\n ]\([٠-٩]+\) \(\(", dhikr["text"]):
            dhikr["text"] = re.sub(r"^\([٠-٩]+\) ", "", dhikr["text"])
        dhikr["count"] = COUNTS.get(dhikr["id"], 1)
        # The weakest note decides: one sound source does not cover the words of another.
        found = [g for g in map(grading, dhikr["notes"]) if g]
        dhikr["grading"] = max(found, key=GRADINGS.index, default="none")
        if dhikr["id"] in QURAN:
            dhikr["quran"] = [
                {"surah": r[0], "from": r[1], "to": r[2], "whole": len(r) == 3} for r in QURAN[dhikr["id"]]
            ]
    left = [key for key in notes if key[0] > FIRST_PAGE]
    assert not left, f"notes that belong nowhere: {left}"
    return {
        "book": "حصن المسلم من أذكار الكتاب والسنة",
        "author": "د. سعيد بن علي بن وهف القحطاني",
        "publisher": "مطبعة سفير، الرياض",
        "textFrom": "https://shamela.ws/book/31307",
        "chapters": chapters,
    }


if __name__ == "__main__":
    data = build(Path(sys.argv[1]))
    target = Path(__file__).resolve().parent.parent / "assets/adhkar/hisn.json"
    target.write_text(json.dumps(data, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    print(len(data["chapters"]), "chapters,", sum(len(c["adhkar"]) for c in data["chapters"]), "adhkar")

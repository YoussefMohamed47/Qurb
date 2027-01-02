#!/usr/bin/env python3
"""Makes assets/adhkar/hisn.json from the pages of https://shamela.ws/book/31307.

Usage: python3 -I tool/build_hisn.py FOLDER
FOLDER holds the pages as 1.html to 151.html. The text is copied as it is: only the page breaks are joined, and
each footnote mark becomes ⟦n⟧, with n counted inside its own dhikr. Only the adhkar in EDITION_42 differ from
Shamela. See docs/adr/0004-hisn-al-muslim-text.md.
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
    96: 100, 97: 3, 98: 10, 99: 3, 104: 3, 130: 3, 148: 7,
}

# The Quran inside a dhikr, as [surah, first ayah, last ayah]. When only a part is said, the first and
# last word of it follow, counted from 1 over the Tanzil text of these ayat, pause marks included.
LAST_THREE = [[112, 1, 4], [113, 1, 5], [114, 1, 6]]
QURAN = {
    4: [[3, 190, 200]], 50: [[23, 14, 14, 19, 22]], 70: LAST_THREE, 71: [[2, 255, 255]],
    74: [[3, 159, 159, 21, 29]], 75: [[2, 255, 255]], 76: LAST_THREE, 99: LAST_THREE,
    100: [[2, 255, 255]], 101: [[2, 285, 286]], 135: [[57, 3, 3]], 206: [[43, 13, 14, 12, 24]],
    207: [[43, 13, 14, 12, 24]], 235: [[2, 201, 201, 4, 14]], 236: [[2, 158, 158, 2, 7]],
}

# Where the 42nd edition differs, copied from its printed pages. In 20 and 21 the print has أَغْفِرْ, ذَنوبي
# and ذَنُوبِي. Youssef had these vowel marks corrected on 2027-01-02, as https://dorar.net/hadith/sharh/26063 writes them.
# id: (changes in the text, changes in the notes, new notes by their place). Never add one without the page.
EDITION_42 = {
    18: (  # Page 21.
        [("((بِسْمِ اللَّهِ وَلَجْنَا", "((اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ الْمَوْلَجِ وَخَيْرَ المَخْرَجِ، بِسْمِ اللَّهِ وَلَجْنَا")],
        [("٤/ ٣٢٥، ٥٠٩٦", "٤/ ٣٢٥، برقم ٥٠٩٦")],
        {},
    ),
    20: (  # Page 24.
        [
            ("⟦5⟧", "⟦6⟧"),
            ("((اللَّهُمَّ افْتَحْ لِي", "((اللَّهُمَّ [اغْفِرْ لِي ذُنوبي وَ] ⟦5⟧ افْتَحْ لِي"),
        ],
        [("ص ٦٠٧", "ص ٧٠٦")],
        {5: "ابن ماجه برقم ٧٧١، وصححه الألباني في صحيح ابن ماجه ١/ ١٢٨."},
    ),
    21: (  # Page 24.
        [
            ("⟦2⟧", "⟦3⟧"),
            ("بِسْمِ اللَّهِ وَالصّلَاةُ", "بِسْمِ اللَّهِ، وَالصَّلَاةُ"),
            (
                "رَسُولِ اللَّهِ، اللَّهُمَّ إِنِّي",
                "رَسُولِ اللَّهِ، [اللَّهُمَّ اغْفِرْ لِي ذُنُوبِي] ⟦2⟧، اللَّهُمَّ إِنِّي",
            ),
            ("فَضْلِك،", "فَضْلِكَ،"),
        ],
        [],
        {2: "ابن ماجه، برقم ٧٧١، وصححه الألباني في صحيح ابن ماجه، ١/ ١٢٨."},
    ),
    104: (  # Page 73.
        [("عِبَادَكَ)) ⟦2⟧", "عِبَادَكَ)) (ثلاثَ مِرَار) ⟦2⟧")],
        [("برقم ٣٣٩٨، وانظر", "برقم ٣٣٩٨، وصححه لغيره محققو المسند، ٤٤/ ٦٥، برقم ٢٦٤٦٤، وانظر")],
        {},
    ),
    159: ([("فِي حَسَنَاتِهِ", "فِي إِحْسَانِهِ")], [], {}),  # Page 100.
    229: ([("بِاللَّهِ مِنْهُنَّ؛", "بِاللَّهِ مِنَ الشَّيطَانِ؛")], [], {}),  # Page 132.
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


# The verdict of al-Albani and the book and number it is in, each read on https://dorar.net on 2027-01-02. They are
# for the adhkar whose footnote only points to a book. Four such adhkar are left out, see docs/ADHKAR_REVIEW.md.
# Never add one without reading its page.
DORAR = {
    3: "حسن، صحيح الترمذي ٣٤٠١",
    7: "صحيح، صحيح أبي داود ٤٠٢٠",
    8: "صحيح، صحيح ابن ماجه ٢٨٧٩",
    9: "صحيح، صحيح الترمذي ٦٠٦",
    14: "صحيح، صحيح الترمذي ٥٥",
    16: "صحيح، صحيح أبي داود ٥٠٩٥",
    17: "صحيح، صحيح أبي داود ٥٠٩٤",
    33: "صحيح، صحيح ابن ماجه ٧٣٣",
    41: "صحيح، صحيح ابن ماجه ٧٣٣",
    48: "صحيح، صحيح ابن ماجه ٧٣٩",
    49: "حسن، صحيح أبي داود ٨٥٠، وصحيح ابن ماجه ٧٤٠",
    61: "صحيح، صحيح أبي داود ٧٩٢",
    64: "صحيح على شرط مسلم، أصل صفة الصلاة ٣/١٠١٧",
    70: "صحيح، صحيح أبي داود ١٥٢٣",
    73: "صحيح، صحيح ابن ماجه ٧٦٢",
    76: "حسن، صحيح أبي داود ٥٠٨٢",
    78: "صحيح، صحيح الترمذي ٣٣٩١",
    84: "صحيح، صحيح ابن ماجه ٣١٣٥",
    85: "صحيح، صحيح الترمذي ٣٥٢٩",
    90: "صحيح، صحيح الجامع ٤٦٧٤",
    92: "صحيح، صحيح أبي داود ٥٠٧٧، والسلسلة الصحيحة ١١٣",
    97: "صحيح، صحيح الترغيب ٦٥٢",
    109: "صحيح، صحيح الترمذي ٣٥٢٩",
    110: "صحيح، صحيح الجامع ٤٨٧٣",
    113: "حسن، صحيح الترمذي ٣٥٢٨",
    116: "صحيح، صحيح أبي داود ١٤٢٥",
    117: "صحيح، صحيح أبي داود ١٤٢٧",
    125: "صحيح، صحيح أبي داود ١٥٢٥",
    127: "صحيح، صحيح أبي داود ٢٦٣٢",
    136: "حسن، صحيح الترمذي ٣٥٦٣",
    148: "صحيح، صحيح الترمذي ٢٠٨٣",
    153: "صحيح، صحيح أبي داود ٣١١٦",
    157: "صحيح، صحيح ابن ماجه ١٢٢٦",
    158: "صحيح، صحيح ابن ماجه ١٢٢٧",
    175: "صحيح بشواهده، الكلم الطيب ١٦٢",
    176: "حسن، صحيح أبي داود ٢٣٥٧",
    178: "صحيح، صحيح الترمذي ١٨٥٨",
    179: "حسن، صحيح الترمذي ٣٤٥٥",
    180: "حسن، إرواء الغليل ١٩٨٩",
    189: "صحيح، صحيح الترمذي ٢٧٣٩",
    190: "صحيح، صحيح أبي داود ٢١٣٠",
    191: "حسن، صحيح أبي داود ٢١٦٠",
    194: "صحيح، صحيح الترمذي ٣٤٣٢",
    195: "صحيح، صحيح الترمذي ٣٤٣٤",
    198: "صحيح، صحيح الترمذي ٢٠٣٥",
    202: "صحيح، صحيح النسائي ٤٦٩٧",
    203: "صحيح، صحيح الجامع ٣٧٣١",
    206: "صحيح، صحيح الترمذي ٣٤٤٦",
    211: "صحيح، صحيح ابن ماجه ٢٢٩٥",
    213: "حسن صحيح، صحيح الترمذي ٣٤٤٤",
    221: "صحيح، صحيح الجامع ٢٨٧٨",
    242: "حسن، صحيح ابن ماجه ١١٥١",
    251: "صحيح، صحيح الترمذي ٣٥٧٩",
}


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


def follow_edition_42(dhikr):
    """Each change must fit exactly once, so a change in the source is noticed."""
    in_text, in_notes, new_notes = EDITION_42[dhikr["id"]]
    for old, new in in_text:
        assert dhikr["text"].count(old) == 1, f"{dhikr['id']}: {old}"
        dhikr["text"] = dhikr["text"].replace(old, new)
    for old, new in in_notes:
        assert sum(note.count(old) for note in dhikr["notes"]) == 1, f"{dhikr['id']}: {old}"
        dhikr["notes"] = [note.replace(old, new) for note in dhikr["notes"]]
    for place, note in new_notes.items():
        dhikr["notes"].insert(place - 1, note)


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
        if dhikr["id"] in EDITION_42:
            follow_edition_42(dhikr)
        # Its place in the chapter, which the screen shows by itself. It stays where it counts parts of one dhikr.
        if not re.search(r"[\n ]\([٠-٩]+\) \(\(", dhikr["text"]):
            dhikr["text"] = re.sub(r"^\([٠-٩]+\) ", "", dhikr["text"])
        dhikr["count"] = COUNTS.get(dhikr["id"], 1)
        # The weakest note decides: one sound source does not cover the words of another.
        found = [g for g in map(grading, dhikr["notes"]) if g]
        dhikr["grading"] = max(found, key=GRADINGS.index, default="none")
        if dhikr["id"] in DORAR:
            assert dhikr["grading"] == "listed", f"{dhikr['id']}: the footnote already grades it"
            dhikr["grading"] = "dorar"
            dhikr["dorar"] = DORAR[dhikr["id"]]
        if dhikr["id"] in QURAN:
            dhikr["quran"] = [
                {"surah": r[0], "from": r[1], "to": r[2], **({"words": r[3:]} if r[3:] else {})} for r in QURAN[dhikr["id"]]
            ]
    left = [key for key in notes if key[0] > FIRST_PAGE]
    assert not left, f"notes that belong nowhere: {left}"
    return {
        "book": "حصن المسلم من أذكار الكتاب والسنة",
        "author": "د. سعيد بن علي بن وهف القحطاني",
        "publisher": "مطبعة سفير، الرياض",
        "textFrom": "https://shamela.ws/book/31307",
        "edition42": sorted(EDITION_42),
        "chapters": chapters,
    }


if __name__ == "__main__":
    data = build(Path(sys.argv[1]))
    target = Path(__file__).resolve().parent.parent / "assets/adhkar/hisn.json"
    target.write_text(json.dumps(data, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    print(len(data["chapters"]), "chapters,", sum(len(c["adhkar"]) for c in data["chapters"]), "adhkar")

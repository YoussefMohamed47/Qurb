"""Compares assets/adhkar/hisn.json with the Word file of the book on IslamHouse, and opens the chapters that match.

    python3 -I tool/check_hisn.py <ar_Hisn_Almuslim.docx>

Download the file from https://islamhouse.com/ar/books/2522/, which calls it the approved edition. It does not name the edition.
Letters, vowel marks, punctuation and footnotes must all be the same. Only typing differences are allowed: spaces, kashida,
dashes, the last full stop, and the signs that the Word file draws with special fonts. A chapter that does not match stays closed until
Youssef has compared it with the book; its number then goes into BY_YOUSSEF. See docs/adr/0004-hisn-al-muslim-text.md.
"""

import json
import re
import sys
import unicodedata
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

# Chapters that he opened himself, after the differences were shown to him and seen on the pages of the 42nd edition.
# In 13 and 14 he also had two misprinted vowel marks corrected.
BY_YOUSSEF = [11, 13, 14, 16, 28, 55, 111]

WORD = "{http://schemas.openxmlformats.org/wordprocessingml/2006/main}"
ASSETS = Path(__file__).resolve().parent.parent / "assets/adhkar"
DIGITS = str.maketrans("٠١٢٣٤٥٦٧٨٩", "0123456789")

# What the special fonts of the Word file draw. The words are those of Shamela, in the same places.
SIGNS = {
    "ﭑ ﭒ ﭓ": "بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ",
    "<F072>": "صلى الله عليه وسلم",
    "×": "صلى الله عليه وسلم",
    "<F049>": "سبحانه وتعالى",
    "<F074>": "رضي الله عنه",
    "^": "رضي الله عنهما",
    "’": "رضي الله عنها",
    "‘": "رحمه الله",
    # The long vowel over the letters that open surah 32.
    "%": "",
}

# Punctuation that differs without changing a word: {dhikr: (in the Word file, in ours)}.
PUNCTUATION = {138: ("(ثلاثاً)", "ثلاثاً"), 267: ("وسلم -:", "وسلم -")}


def paragraph(node):
    text = ""
    for part in node.iter():
        if part.tag == WORD + "t":
            text += part.text or ""
        elif part.tag in (WORD + "tab", WORD + "br"):
            text += " "
        elif part.tag == WORD + "footnoteReference":
            text += f"⟦{part.get(WORD + 'id')}⟧"
        elif part.tag == WORD + "sym":
            text += f"<{part.get(WORD + 'char')}>"
    return text.strip()


def read_word(path):
    """The adhkar as {id: (chapter, text)}, the words before them as {chapter: text}, and the footnotes."""
    with zipfile.ZipFile(path) as file:
        body = ET.fromstring(file.read("word/document.xml"))
        foot = ET.fromstring(file.read("word/footnotes.xml"))
    notes = {f.get(WORD + "id"): " ".join(paragraph(p) for p in f.iter(WORD + "p")) for f in foot}
    titles, intros, adhkar = {}, {}, {}
    for node in body.iter(WORD + "p"):
        text = paragraph(node)
        plain = text.translate(DIGITS)
        title = re.match(r"(\d+)\s*[ـ-]+\s*(.+)", plain)
        dhikr = re.match(r"(\d+)\s*-\s*(\(\d+\))?", plain)
        # The heading of chapter 110 has a hyphen, as the adhkar do. No heading has a quotation.
        if title and int(title[1]) == len(titles) + 1 and "((" not in text and ("ـ" in text[:7] or len(titles) == 109):
            titles[len(titles) + 1] = text[title.start(2):]
            intros[len(titles)] = ""
        elif titles and dhikr and int(dhikr[1]) == len(adhkar) + 1:
            adhkar[len(adhkar) + 1] = (len(titles), text[dhikr.end():])
        elif "الفهرس" in text and len(adhkar) == 267:
            break
        elif adhkar and adhkar[len(adhkar)][0] == len(titles):
            adhkar[len(adhkar)] = (len(titles), adhkar[len(adhkar)][1] + " " + text)
        elif titles:
            intros[len(titles)] += " " + text
    return titles, intros, adhkar, notes


def same_typing(text):
    for sign, words in SIGNS.items():
        text = text.replace(sign, words)
    text = unicodedata.normalize("NFC", text.translate(DIGITS))
    text = re.sub(r"\(?⟦\d+⟧\)?", "", text)
    # Honorifics are typed with and without vowel marks.
    text = text.replace("صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ", "صلى الله عليه وسلم")
    text = re.sub(r"[\sـ–\-\u200c-\u200f\u202a-\u202e]", "", text)
    # The Word file joins the first number of a list to the number of the dhikr.
    text = re.sub(r"^\(1\)", "", text).removesuffix(".")
    return text.replace("ا\u064b", "\u064bا")


def differences(book, word):
    titles, intros, adhkar, notes = word
    for chapter in book["chapters"]:
        number = chapter["id"]

        def compare(place, ours, text):
            found = [notes[i].removeprefix("()") for i in re.findall(r"⟦(\d+)⟧", text)]
            if same_typing(ours["text"]) != same_typing(text):
                yield number, place, "text"
            if [same_typing(n) for n in ours["notes"]] != [same_typing(n) for n in found]:
                yield number, place, "notes"

        if same_typing(chapter["title"]) != same_typing(titles[number]):
            yield number, "title", "text"
        yield from compare("intro", chapter, intros[number])
        for dhikr in chapter["adhkar"]:
            place, text = adhkar[dhikr["id"]]
            text = text.replace(*PUNCTUATION.get(dhikr["id"], ("", "")), 1)
            if place != number:
                yield number, dhikr["id"], "chapter"
            yield from compare(dhikr["id"], dhikr, text)


if __name__ == "__main__":
    book = json.loads((ASSETS / "hisn.json").read_text(encoding="utf-8"))
    found = list(differences(book, read_word(sys.argv[1])))
    for item in found:
        print(*item)
    closed = {number for number, _, _ in found} - set(BY_YOUSSEF)
    opened = [chapter["id"] for chapter in book["chapters"] if chapter["id"] not in closed]
    (ASSETS / "reviewed.json").write_text(json.dumps(opened) + "\n", encoding="utf-8")
    print(len(opened), "chapters open, closed:", sorted(closed))

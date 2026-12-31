"""Compares the whole Quran text of the app with the text of the Madinah Mushaf (Hafs) of the King Fahd Complex.

    python3 -I tool/check_quran.py <hafsData_v18.json>

The file is the Complex's own data for developers. Its site refused the connection, so it was taken from a copy:
https://github.com/ibnhazm/KFGQPC (hafs/data). quran.com serves the same text. It is not in the repo.
Letters and vowel marks must be the same. The two texts write some signs with different characters: these are listed below, and
nothing else is allowed. Pause marks are only counted, because editions of the Mushaf differ in them. An ayah
that differs must be in AYAT_NOT_SHOWN in Ayah.kt. See docs/adr/0002-tanzil-quran-text.md.
"""

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
AYAH = ROOT / "android/app/src/main/kotlin/com/youssef/qurb/quran/Ayah.kt"
IQLAB = {"\u064e": "\u064b", "\u064f": "\u064c", "\u0650": "\u064d"}


PAUSE = "[\u06d6-\u06db]"
# The ways to write a hamza on nothing, on alef, on ya and on waw, and the line over a word of sajdah.
SAME = {
    "\u0654\u064e\u0627": "\u0623\u0653",
    "\u0626": "\u0649\u0655",
    "\u0624\u0650": "\u0648\u0655\u0650",
    "\u0670\u0654": "\u0670\u0621",
    "\u06e4": "",
}


def common(text):
    """What both texts share: no spaces, kashida or rub-el-hizb and sajdah signs, and one character for the final ya."""
    text = re.sub(r"[\s\u00a0\u0640\u06de\u06e9]", "", text).replace("\u064a", "\u0649")
    for one, other in SAME.items():
        text = text.replace(one, other)
    return text


def from_complex(text):
    """Writes the text of the Complex with Tanzil's characters."""
    text = re.sub(r"[\s\u00a0]*[٠-٩]+\s*$", "", text)
    # The silent letter's circle, then the sukun.
    text = text.replace("\u0652", "\u06df").replace("\u06e1", "\u0652")
    # Tanzil has one shape for each tanween. The Mushaf has a second one, for the rules of recitation.
    text = text.replace("\u0657", "\u064b").replace("\u065e", "\u064c").replace("\u0656", "\u064d")
    return re.sub("([\u064e\u064f\u0650])(?=[\u06e2\u06ed])", lambda mark: IQLAB[mark[1]], text)


def read_tanzil():
    """The ayat, without the basmala that the file puts before a surah."""
    ayat = {}
    for line in (ROOT / "assets/quran/quran-uthmani.txt").read_text(encoding="utf-8").splitlines():
        if line.count("|") == 2:
            surah, ayah, text = line.split("|")
            has_basmala = ayah == "1" and surah not in ("1", "9")
            ayat[int(surah), int(ayah)] = text.split(" ", 4)[4] if has_basmala else text
    return ayat


if __name__ == "__main__":
    ours = read_tanzil()
    data = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8-sig"))
    book = {(a["sora"], a["aya_no"]): from_complex(a["aya_text"]) for a in data}
    assert ours.keys() == book.keys()
    different, pauses = [], 0
    for ref, text in ours.items():
        a, b = common(text), common(book[ref])
        if re.sub(PAUSE, "", a) != re.sub(PAUSE, "", b):
            different.append(ref)
        elif a != b:
            pauses += 1
    print(len(ours), "ayat. Different:", different, "Only in pause marks:", pauses)
    not_shown = AYAH.read_text(encoding="utf-8").split("AYAT_NOT_SHOWN", 1)[1].split("\n", 1)[0]
    hidden = {(int(s), int(a)) for s, a in re.findall(r"AyahRef\((\d+), (\d+)\)", not_shown)}
    sys.exit(bool(set(different) - hidden))

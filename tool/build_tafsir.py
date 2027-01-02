"""Writes al-Tafsir al-Muyassar into assets/tafsir/: muyassar.json, and the font of the Quran words quoted in it.

    python3 -I tool/build_tafsir.py <simplified-tafsir-data-3.0.zip>

The file comes from qurancomplex.gov.sa/quran-developer-platform. Nothing this script writes is in git, as with the Mushaf.
The text is not changed. Only the markup around the quoted words is taken apart, because they need another font.

It stops with an error when the file is not the one that was checked, when an ayah is missing or out of order, or when the font
cannot draw a quoted word. Run tool/build_mushaf.py first: the numbers of the ayat come from its pages.json.
"""

import csv
import hashlib
import io
import json
import re
import sys
import zipfile
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_mushaf import ROOT, characters, check  # noqa: E402

OUT = ROOT / "assets/tafsir"
CHECKSUM = "443a6927dbbf9df0fb63792dc83b83511f7d308f3ec322c9230fbebfe3c69c86"
# The font has no alef with a madda. It is only in "آمين" at 1:7, which is not from the Quran, and the font of the app draws it.
NOT_IN_FONT = {0x622}
QUOTE = re.compile(r"<span class='aya'>(.*?)</span>", re.DOTALL)


def main(path):
    data = Path(path).read_bytes()
    check(hashlib.sha256(data).hexdigest() == CHECKSUM, f"{path} is not the checked file")
    with zipfile.ZipFile(io.BytesIO(data)) as archive:
        table = archive.read("hafs_tafseerMouaser_v3_data/tafseerMouaser_v03.csv").decode("utf-8-sig")
        font = archive.read("hafs_tafseerMouaser_v3_fonts/uthmanic_hafs_v20.ttf")
    drawn = characters(font)

    entries = []
    numbers = []
    for row in csv.DictReader(io.StringIO(table, newline="")):
        surah, ayah, text = int(row["sura_no"]), int(row["aya_no"]), row["aya_tafseer"]
        numbers.append((surah, ayah))
        # Every second part is a quote from the Quran.
        parts = QUOTE.split(text)
        check(text.strip(), f"{surah}:{ayah} is empty")
        check("<" not in "".join(parts), f"{surah}:{ayah} has unknown markup")
        missing = {ord(sign) for quote in parts[1::2] for sign in quote if not sign.isspace()} - drawn - NOT_IN_FONT
        check(not missing, f"{surah}:{ayah} has signs that the font cannot draw: {[hex(sign) for sign in missing]}")
        if entries and entries[-1][0] == surah and entries[-1][3] == parts:
            entries[-1][2] = ayah  # One text for several ayat.
        else:
            entries.append([surah, ayah, ayah, parts])

    surahs = json.loads((ROOT / "assets/mushaf/pages.json").read_text(encoding="utf-8"))["surahs"]
    expected = [(index, ayah) for index, surah in enumerate(surahs, 1) for ayah in range(1, surah["ayat"] + 1)]
    check(numbers == expected, "the ayat are not all there, once and in order")

    OUT.mkdir(parents=True, exist_ok=True)
    text = json.dumps({"entries": entries}, ensure_ascii=False, separators=(",", ":"))
    (OUT / "muyassar.json").write_text(text, encoding="utf-8", newline="\n")
    (OUT / "hafs.ttf").write_bytes(font)
    shared = [entry[:3] for entry in entries if entry[1] != entry[2]]
    print(f"{len(numbers)} ayat in {len(entries)} entries. Shared: {shared}")


if __name__ == "__main__":
    check(len(sys.argv) == 2, __doc__)
    main(sys.argv[1])

"""Writes assets/quran/joined_ayat.txt: the ayat that end with the pause mark "لا" (do not stop here).

    curl -L https://api.quran.com/api/v4/quran/verses/indopak -o indopak.json
    python3 -I tool/build_joined_ayat.py indopak.json

The marks are those of the IndoPak text on quran.com. The Madinah Mushaf has no marks at the end of an ayah.
Only the numbers are kept. The text that the app shows is always Tanzil's.
"""

import json
import re
import sys
from pathlib import Path

TARGET = Path(__file__).resolve().parent.parent / "assets/quran/joined_ayat.txt"
LA = "\u06d9"

if __name__ == "__main__":
    verses = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))["verses"]
    assert len(verses) == 6236
    # Another mark can stand beside it, such as the sign of a ruku.
    joined = [v["verse_key"] for v in verses if LA in re.sub("[\u200b-\u200f\ufeff\\s]", "", v["text_indopak"])[-3:]]
    head = "# Ayat that are read with the next one, from the IndoPak text on quran.com. Made by tool/build_joined_ayat.py.\n"
    TARGET.write_text(head + "".join(key.replace(":", "|") + "\n" for key in joined), encoding="utf-8")
    print(len(joined))

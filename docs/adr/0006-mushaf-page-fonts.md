# ADR-0006: The Mushaf page is drawn with the fonts of the King Fahd Complex

**Accepted by Youssef on 2027-01-02.**

## Decision

The page of the Quran is the printed Madinah Mushaf (1421H), line by line. It is drawn from the layout and the page fonts that
[QUL](https://qul.tarteel.ai) offers, one font for each of the 604 pages. The Tanzil text of ADR-0002 stays for the widgets, the
adhkar and the search.

## Why

- The page looks like the printed one. Flowing text has other line breaks.
- The fonts hold whole words, so the signs are those of the Complex and not of another font.

## Consequences

- The app is about 136 MB larger.
- The files are not in git: the layout is listed as CC BY 4.0, but the terms of the fonts were not read. A fresh clone builds without them, and the
  page says that they are missing. A release bundle cannot be built while they are there.
- `tool/build_mushaf.py` checks the files against the Complex's official text before it writes them.

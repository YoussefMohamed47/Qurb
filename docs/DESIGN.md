# Design

All planned screens: [Qurb app design](https://claude.ai/artifact/71HaVPbixudZDm8LCQkorT) (private).
Only the Phase 1 screens, the widgets and the adhkar screens are built. The others are drawings until their phase starts.

**The rule:** the app takes the colour of the next prayer, like the sky at that time.

| Prayer | Colour |
|---|---|
| Fajr | `#1F4668` |
| Dhuhr | `#1A6C9E` |
| Asr | `#9E500D` |
| Maghrib | `#97304A` |
| Isha | `#2B2A55` |

- **Amiri Bold:** prayer names, always with tashkeel, and large titles. Use the `PrayerTitle` widget for
  large names. Check any new size with "الظُّهْر": its stacked shadda and damma make it the tallest.
- **IBM Plex Sans Arabic:** everything else.
- Both fonts use the SIL Open Font License. The licence files are in `assets/fonts/`.
- Glassify's lettering is hand-drawn artwork, not a font, so nothing was taken from it.
- The native copy of the colours is `res/values/colors.xml`, with lighter ones for dark notifications in
  `res/values-night/colors.xml`.
- The sky colours of the widgets are in `res/values/sky.xml`. The skyline is `res/drawable/skyline.xml`.
  The app's home screen has a copy of both, in `prayer_look.dart` and `sky_painter.dart`. Change them together.
- The closed Now Bar is Samsung's own card without an icon. A light fills it from the right, behind our lettering and the countdown.
- The app icon is our own drawing: arches inside each other lead to the light, for the meaning of the name, nearness. Its colours are
  those of the Fajr sky. `res/drawable/ic_launcher_foreground.xml`, and `ic_launcher_monochrome.xml` for the themed icons.
- The ayah widget uses Amiri Bold, always. The Mushaf page has its own fonts (ADR-0006).
- **The Mushaf page** fills the screen and is not as drawn on the canvas: no frame and no title bar. Dark at first, or light, with the colours of
  `MushafColors`. It does not take the colour of the prayer. The ornament of the page number is our own.

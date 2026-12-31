# Qurb

قُرب: a personal, offline-first Islamic app for Android. It keeps the next prayer visible in the
Samsung Now Bar.

**Status (31 December 2026):** in development. The tests on the target phone, a Galaxy S25 FE, are still open.

| Phase | Content | State |
|---|---|---|
| 1 | Prayer times and the Now Bar | Written |
| 2 | Four prayer widgets, the ayah widget, their settings and the home screen | Written. The ayah widget shows no ayah until its list is reviewed |
| 3 | Adhkar | The text and the screens are written. 130 of the 132 chapters are open |
| 4 | Quran and wird | Not started |
| 5 | Hadith and fasting | Not started |

Now Bar, alarms, widgets and prayer times are native Kotlin. The screens are Flutter. There is no server.

## Setup

```bash
flutter pub get
```

```bash
dart run build_runner build --delete-conflicting-outputs
```

```bash
flutter run
```

## Documents

- [Requirements](docs/PRD.md)
- Plans: [Phase 1](docs/PHASE_1_PLAN.md), [Phase 2](docs/PHASE_2_PLAN.md), [ayah widget](docs/AYAH_WIDGET_PLAN.md), [Phase 3](docs/PHASE_3_PLAN.md)
- [Adhkar review](docs/ADHKAR_REVIEW.md)
- [Design](docs/DESIGN.md)
- [Build and run](docs/BUILD.md)
- [Feature map](docs/FEATURE_MAP.md)
- [Device test log](docs/DEVICE_TEST_LOG.md)
- [Decisions](docs/adr/README.md)
- [Glossary](GLOSSARY.md)

## Sources

- Quran text: [Tanzil Project](https://tanzil.net), CC BY 3.0, unchanged.
- Adhkar: حصن المسلم, د. سعيد بن علي بن وهف القحطاني, copied from [Shamela](https://shamela.ws/book/31307), with six adhkar from the 42nd edition. وقف لله تعالى.
- Fonts: Amiri and IBM Plex Sans Arabic, SIL Open Font License.

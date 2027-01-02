# CLAUDE.md

<!--
Golden Test: "Would removing this rule cause Claude to make mistakes?"
If not, cut it. Don't restate defaults Claude already knows.
-->

# Section A — General Engineering Rules

## 1) Workflow (YOU MUST FOLLOW)

- One phase at a time. Do not start a phase until the previous one is confirmed on the phone and
  recorded in `docs/DEVICE_TEST_LOG.md`
- Each phase: read its section in `docs/PRD.md` → propose a plan → wait for approval → code and
  tests → stop so Youssef can try it
- Get confirmation before anything that changes git (commit, push, branch, reset) or the project setup
- Never build an idea listed under "Ideas not confirmed yet" in the PRD without asking
- New or changed requirement → check `docs/FEATURE_MAP.md`, then **ask** whether it goes into an
  existing feature or a new one. Then update the related docs (PRD, `GLOSSARY.md`, ADR, Feature Map)
- Before writing or reviewing Flutter code → use the `flutter-dev:flutter-dev` skill. Where it
  disagrees with this file, this file wins
- Before calling a task done → run analyze and tests, then review the diff
- Passing tests do not prove Now Bar behaviour. Say "not verified on the phone" until it is

## 2) Architecture

- Layer boundaries: presentation → domain ← data. Never bypass a layer
- UI has ZERO business logic: rendering, interaction and state observation only
- Reusable code used in 2+ places goes in `core/`. Check there before adding a helper
- Do not introduce new abstractions or patterns without justification

## 3) Errors

- Handle null, empty, loading and error states explicitly. No silent failures
- Catch errors at the boundary (data layer), not deep inside business logic

## 4) Change Discipline

- Make the smallest change that solves the problem. Fix root causes, not symptoms
- Don't refactor unrelated code unless asked
- Read relevant code before modifying it. State assumptions when unclear

## 5) Dependencies

- No new package without justification. It must be the latest stable and maintained
- Prefer the Android platform API over a Flutter plugin for anything the Now Bar, alarms or widgets use

## 6) Security & Privacy

- **The GitHub repo is public.** Never commit secrets, keystores, real location data or device logs
  containing coordinates
- Never log coordinates or the area name in release builds
- Location stays on the device. The only exception is the platform geocoder, for the area name

## 7) Testing

- Test domain and data logic, in Dart and in Kotlin. Bug fixes include a reproducing test
- Deterministic only: inject the clock, time zone and coordinates. Never read the real time in a test
- One behaviour per test case

---

# Section B — Flutter / Dart Rules

## 1) State Management

- **Cubit/Bloc** only, not Riverpod, Provider or GetX
- Cubits depend ONLY on use cases, never on repositories or data sources
- `setState` only for local UI state, in the smallest widget possible

## 2) Code Generation (Freezed)

- **Freezed** for state unions and immutable entities. Don't hand-write `copyWith` or equality on them
- Generated `*.freezed.dart` / `*.g.dart` files are not committed. After clone, pull, branch switch
  or changing an annotated class, run:
  ```
  dart run build_runner build --delete-conflicting-outputs
  ```
- Upgrade `freezed`, `freezed_annotation` and `build_runner` as a group
- `sealed class` + `switch` is fine for simple unions that need no `copyWith`

## 3) Structure

- `lib/features/{feature}/{data,domain,presentation}/`
- `domain/` has ZERO `package:flutter` imports
- Data layer maps exceptions to a typed `Failure`. Repositories and use cases return
  `Either<Failure, T>` (dartz). Presentation maps failures to Arabic messages
- `get_it`, registered in `lib/core/di/di.dart`

## 4) Widgets

- Create controllers and focus nodes in `initState`, never in `build()`. Dispose them
- `BlocBuilder`/`BlocSelector` on the smallest widget that needs the state
- A scrolling page uses `pagePadding(context)`, so the navigation bar never covers its last item
- Arabic, RTL first: use `EdgeInsetsDirectional`, `AlignmentDirectional`, `start`/`end`

---

# Section C — Kotlin / Now Bar Rules

**Top priority: the Now Bar stays visible. When a trade-off comes up, this wins.**

- Now Bar, alarms, receivers, location and widgets are native Kotlin, and must work when the Flutter
  engine is not running. Never start the engine from a receiver, worker or widget (ADR-0001)
- Prayer times are calculated **in Kotlin only**. Flutter reads them through the platform channel.
  Never add a second calculation in Dart
- Kotlin reads what it needs from native storage. Flutter writes settings through the channel, never
  directly to a file or preferences
- Never update the notification every second. The system chronometer runs the countdown
- No permanently running service unless phone testing shows it is needed
- Alarms are lost on reboot. Every reschedule trigger (boot, package replaced, time, time zone,
  settings, location change) goes through the same single reschedule function
- Always derive the state from "now" and the saved data. Never assume the previous alarm fired
- Promoted notification: no `customContentView`, no `setColorized(true)`, no group summary,
  `contentTitle` set, channel importance above `IMPORTANCE_MIN`. The custom views in
  `SamsungExtras.kt` are the only exception
- Samsung extras are undocumented. Keep them in one file, behind a manufacturer and SDK check. The
  notification must stay correct without them
- Test the Now Bar from the lock screen or home screen, not with the app open
- Pure logic (next prayer, rollover, adhan state) has no Android imports, so it runs in JVM tests

---

# Section D — Religious Content (YOU MUST FOLLOW)

- Never generate, complete, correct, paraphrase or type from memory any Quran, hadith, dhikr or
  tafsir text, including in tests, mocks, examples and screenshots. Load it from the source files
- Never normalise, trim or re-encode source text. Search uses a separate normalised copy
- Always show the source. Never show a hadith without its grading
- Keep a checksum of the Quran files and a test that fails if the text changes
- If a source is missing something, show nothing instead of guessing
- Check a source's terms before adding its files. The repo is public, so committing is redistributing

---

# Section E — Project Map (read selectively)

- **Scope:** personal app, one phone: Galaxy S25 FE, One UI 9.0 (Android 17). Android only, not for
  Google Play. Package `com.youssef.qurb`
- **Requirements:** `docs/PRD.md`. Its "Known and unknown" facts are unverified until
  `docs/DEVICE_TEST_LOG.md` says so
- **Current phase:** Phase 2. The four prayer widgets, their settings screen and the new home screen (steps 1 to 4) are written, and the ayah widget (step 5), which picks from the whole Quran. The text was compared with the Madinah Mushaf text (`tool/check_quran.py`). All S25 FE tests, those of
  Phase 1 included, are left to the end at Youssef's request. See `docs/PHASE_2_PLAN.md` and `docs/PHASE_1_PLAN.md`
  Phase 3 (adhkar): the text and the screens (steps 1 and 2) are written. A chapter opens only when it matches the
  approved Word file or Youssef has compared it: `tool/check_hisn.py` writes `assets/adhkar/reviewed.json` (all 132 are open). See `docs/PHASE_3_PLAN.md`
  Steps 3 to 5 (hourly dhikr, adhkar widget, Now Bar button) are written too, not tested on the phone.
  The adhan notification: steps 1 and 2 of `docs/ADHAN_PLAN.md` and the virtue of the prayer are written. Its recordings are
  for personal use and never go into git. Read "Before Google Play" there before any publishing
  Phase 4 (Quran and wird): `docs/PHASE_4_PLAN.md` step 1 (the Mushaf page) is written, not tested on the phone.
  Its files are in `assets/mushaf/`, outside git: `tool/build_mushaf.py` (ADR-0006)
  The tafsir came before step 2: al-Muyassar (`tool/build_tafsir.py`, `assets/tafsir/`, outside git) and five that are downloaded on request.
  Sharing a page with the text of the wird is written too. Youssef confirmed both on the phone (2027-01-02), but not the downloads.
  Step 2 (search and coloured bookmarks) is written and confirmed on the phone
- **Terms:** `GLOSSARY.md`. **Find code:** `docs/FEATURE_MAP.md`. **Commands:** `docs/BUILD.md`
- **Why decisions:** `docs/adr/`. Never invent a rationale that was not given
- **App name:** قُرب may change. It lives in one place, `android/app/src/main/res/values/strings.xml`
  Never hardcode it elsewhere
- **Design:** the approved look and all planned screens are linked in `docs/DESIGN.md`. Colours and
  fonts come from `lib/core/theme/app_theme.dart` and `prayer_look.dart`, never typed in a widget
- **Efficiency:** task → PRD section → Feature Map → needed source files → relevant ADR

# Build & Run

Run from the project root. Turn on USB debugging on the phone first.

```bash
flutter pub get
```

Generated `*.freezed.dart` files are not in git, so run this after a clone or pull, too:

```bash
dart run build_runner build --delete-conflicting-outputs
```

```bash
flutter run
```

Checks before calling a task done:

```bash
flutter analyze
```

```bash
flutter test
```

Kotlin unit tests:

```bash
cd android && ./gradlew :app:testDebugUnitTest
```

APK for daily use on the phone, written to `build/app/outputs/flutter-apk/app-release.apk`:

```bash
flutter build apk --release
```

The release build is currently signed with this Mac's debug key. A build signed with a different key
cannot update the installed app: it must be uninstalled first, which deletes its data.

Checked on 2026-12-31: Flutter 3.44.2, Dart 3.12.2, debug build passes (compile and target SDK 36).

## Files that are not in git

The Mushaf and the tafsir are written by two tools, in this order. What to download is at the top of each tool. Without the files the app
builds, and its Quran pages say that they are missing.

```
python -I -X utf8 tool/build_mushaf.py <qpc-v2.db.zip> <qpc-v2-15-lines.db.zip> <"QPC V2 Font.ttf.bz2"> <quran-data-hafs-3.0.zip>
python -I -X utf8 tool/build_tafsir.py <simplified-tafsir-data-3.0.zip>
```

# Plan: the adhan notification

**Status: steps 1 and 2 are written (2026-12-31). Step 1 is partly tested on the phone, step 2 is not verified there.** Youssef chose the Islamweb recordings for now. Requirements: "Adhan notification" in
[PRD.md](PRD.md). The virtue of the prayer comes later, as a feature of its own.

## What it does

- At each of the five adhan times, a notification with the prayer's name and the adhan.
- Settings page "الأذان": a switch for each prayer, the list of voices with a play button, random, and the Fajr voice on its own.
- A button "إيقاف الصوت" on the notification. Dismissing it stops the sound too.
- On silent, vibrate or Do Not Disturb the notification comes without the adhan.

## How the sound plays

**Chosen by Youssef on 2026-12-31, after the channel sound failed on the phone: our own player (`AdhanService`).** The first idea
was the sound of the notification's channel, played by the system:

| Way | For | Against |
|---|---|---|
| Channel sound | The phone's ringer mode and Do Not Disturb decide by themselves. No service | The sound of a channel is fixed, so each voice needs its own channel. The system decides when it stops |
| Our own player in a service | Full control of the sound | [Android 17 restricts sound from the background](https://developer.android.com/about/versions/17/changes/bg-audio). The exception is for alarm sound, which also plays on silent, so we would have to check the ringer mode ourselves |

- Random picks one of the voices at each adhan. "إيقاف الصوت" also removes the notification (Youssef, 2026-12-31). When the adhan ends by itself
  the notification stays, without the button.
- **Not known until tested on the phone:** whether a sound of 3 to 4 minutes plays to its end, whether it stops when the shade is
  opened or the phone is unlocked, and whether the Now Bar stays as it is. If it does not work, stop and ask before trying the service.
- **Tested on 2026-12-31: it does not work.** Opening the shade or lowering the volume stops the adhan, and an app cannot turn that off.
- **Written instead, not verified on the phone:** our own player in a foreground service that lives only while the adhan plays, then ends.
  - It plays as alarm sound: the one kind that Android 17 lets an app with the exact alarm permission start in the background, also
    after the app targets API 37. So its loudness follows the alarm volume
  - Alarm sound also plays on silent, so the app checks first: ringer on normal and Do Not Disturb off, or no sound.
    Turning the ringer to silent or vibrate during the adhan ends it
  - "إيقاف الصوت" and swiping the notification away stop it. A phone call must stop it too
  - Three new permissions in the manifest, without a dialog: `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK` and `WAKE_LOCK`
  - After a reboot within the 5 minutes the notification comes without the sound: Android forbids this service from the boot message
  - One silent channel is then enough, instead of one for each voice

## How it is triggered

- `PrayerRefresher.refresh` stays the one path, and its alarm is already set for the adhan. No new alarm and no new permission.
- A pure function decides: the prayer whose adhan was less than **5 minutes** ago, whose switch is on, and that was not announced yet.
- The last announced adhan is saved before posting, so another refresh, a reboot or a clock change does not repeat it.
- The Now Bar notification is posted first and does not change. A failed adhan notification must not break the alarm chain.
- Dismissing the Now Bar does not turn the adhan off.

## The recordings

- **For now: Islamweb, for personal use on Youssef's phone** (his choice, 2026-12-31). Git ignores both folders, so a fresh clone builds
  without them and the adhan notification is then silent:
  - `assets/audio/`: the files as downloaded, named after the sheikh and Islamweb's file name. Not part of the app. Keep a backup
  - `android/app/src/personal/res/raw/`: the copies that go into the app
- **Before Google Play, or giving the app to anyone.** Youssef asked to be reminded of this, and for Claude to do it, in this order:
  1. Remove the Islamweb files and their names from the app, and put licensed ones in `res/raw/`, with a file that names the source,
     author, licence and any change made. The settings page shows the same
  2. Only then remove the two folders from `.gitignore`. An Islamweb file must never enter git, not even its history
  - The build of a release bundle stops with an error while `src/personal` holds a file. An APK is not stopped: do not send it to anyone
- A Fajr recording is marked as one. At Fajr only a marked one can be picked. With none, the Fajr notification is silent.
- No recording is added before Youssef has listened to it from start to end.

| In the app as | Name in the list | Islamweb file | Length | Bit rate |
|---|---|---|---|---|
| `adhan_ali_mulla` | علي بن أحمد ملا (الحرم المكي) | 4003 | 4:06 | 16 kbps |
| `adhan_hadrawi` | فاروق عبد الرحمن حضراوي (الحرم المكي) | athan2 | 4:40 | 16 kbps |
| `adhan_faidah` | نايف صالح فيده (الحرم المكي) | athan | 3:31 | 16 kbps |
| `adhan_raml` | محمد خليل رمل (الحرم المكي) | 4004 | 3:12 | 16 kbps |
| `adhan_bukhari` | عصام بخاري (الحرم المدني) | 4005 | 4:42 | 16 kbps |
| `adhan_refaat` | محمد رفعت | 1027 | 3:24 | 16 kbps |
| `adhan_albanna` | محمود علي البنا | 1029 | 2:46 | 16 kbps |
| `adhan_shuaisha` | أبو العينين شعيشع | 1024 | 3:56 | 16 kbps |
| `adhan_minshawi` | محمد صديق المنشاوي | 4032 | 4:12 | 16 kbps |
| `adhan_husary` | محمود خليل الحصري | 1030 | 2:07 | 16 kbps |
| `adhan_mustafa_ismail` | مصطفى إسماعيل | 4035 | 3:04 | 32 kbps |
| `adhan_abdulbasit` | عبد الباسط عبد الصمد | 4026 | 4:05 | 16 kbps |
| `adhan_fajr_abdulbasit` | الفجر: عبد الباسط عبد الصمد | 404627 | 4:53 | 320, copied at 128 |
| `adhan_fajr_makkah` | الفجر: الحرم المكي | 1008 | 3:43 | 16 kbps |
| `adhan_fajr_madinah` | الفجر: الحرم المدني | 1014 | 4:40 | 16 kbps |

Not listened to. 16 kbps is poor quality, and the loudness differs by up to 22 dB, so step 3 looks for better files and levels them.

Found on 2026-12-31, from the source pages. Not listened to, and not legal advice:

| Recording | Licence | Notes |
|---|---|---|
| [Fajr, Malmö Mosque, 2012](https://commons.wikimedia.org/wiki/File:Eid_al-Fitr_Fajr_azan_at_Malm%C3%B6_Mosque_-_19_August_2012.webm) | CC BY | Published by the mosque's own channel, which names Besim Azemi. The first licensed Fajr |
| [Great Mosque of Mecca, 2013](https://commons.wikimedia.org/wiki/File:Adhan,_Great_Mosque_of_Mecca_-_Jan_21,_2013.webm) | CC BY | Filmed by a visitor. The muezzin is not named |
| [Mustafa Ismail, 20 adhans](https://archive.org/details/Mustafa_Azan) | None stated | The file names give dates from 1948 to 1978 |

- **Old Egyptian recordings:** [law 82 of 2002](https://www.wipo.int/wipolex/en/text/190001), articles 166 to 168, protects performers and
  producers for 50 years and broadcasters for 20. For producers the [Arabic text](https://ar.wikisource.org/wiki/قانون_82_لسنة_2002_-_مصر) counts from the
  recording or its publication, **whichever is later**; the English translation says the earlier. So the date of publication matters too.
- [US law](https://www.copyright.gov/music-modernization/pre1972-soundrecordings/) can protect recordings from before 1972 until 2067. Whether that covers these
  was not settled, and GitHub is in the US. So these files stay out of git, in an ignored folder, if Youssef chooses them.
- **[Islamweb](https://audio.islamweb.net/audio/adhan/مختارات-من-الأذان)** (found by Youssef) has the named sheikhs, and a filter for Fajr. Its
  [terms](https://www.islamweb.net/ar/article/226933) (28 April 2026) allow a download for personal, non-commercial use, and forbid copying or
  publishing for the public without written consent. So its files may be used on Youssef's phone and never go into git. The terms also forbid
  collecting data by a script: pick and download the few files by hand. Fajr there: Abdul Basit (404627, 404628), Mecca (122646),
  Madinah (122652), Cairo (122661), al-Afasy (206932, 206933).
- No open licence was found for Ali Mulla, Refaat, Abdul Basit, al-Minshawi or al-Husary.

## Work, in order

Each step ends with a **stop** for Youssef.

1. **One voice, on the phone.** The trigger with its tests, one recording, and a debug button that posts the notification at once. This answers the unknowns.
2. **The settings:** the five switches, the list, random, play and stop. The five are on until the user switches one off, and the
   first voice is Abdul Basit. The notification names the voice.
3. **The other recordings**, and Fajr when there is one.

## Tests

- An adhan is announced once, however many refreshes run. The next prayer is announced again.
- At 4:59 late it is announced. At 5:00 it is not.
- A prayer that is switched off is never announced. Neither are sunrise and Duha.
- At Fajr a normal recording is never picked, also with random. With no Fajr recording the silent channel is used.
- After a reboot, a time change and a time zone change, a past adhan is not announced.

## Decisions for Youssef

1. **The full adhan**, not a short one? Recommended: full, with the stop button.
2. **Which voices**, of the five in the PRD?
3. **Late alarm:** 5 minutes at most? Recommended: yes.
4. **Permission for named sheikhs:** should a request be written to a rights holder, also for a Fajr recording?

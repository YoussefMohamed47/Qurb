# Device Test Log

What was actually seen on the Galaxy S25 FE. A phase is done only when its results are here.
Do not write a result that was not seen on the phone.

One UI 9.0 / Android 17 (SDK 37) / build S731BXXSCCZL1, read from the phone on 2026-12-31

## Phase 1: Now Bar variants

Leave the app before looking. Test with no other Live Update (music, timer, call) running.

| Variant | `canPostPromoted` | `hasPromotable` | Now Bar | Lock screen | Shade | Date and notes |
|---|---|---|---|---|---|---|
| A. Official | | | | | | |
| B. Automation extra | | | | | | |
| C. Samsung custom, attempt 1 | | | | | | |
| C. Samsung custom, attempt 2 (sky background) | | | | | | |
| D. Samsung's own card, tinted | | | | | | |
| D, attempt 2. No icon and no tint | | | | | | |
| D, attempt 3. The filling pill inside Samsung's card | | | | | | |

Seen on the S25 FE, 2026-12-31, variant B: the system reported it as promoted, and the Now Bar on the lock screen
showed only the Gemini icon and "قُرب", with no prayer, time or countdown. The notification itself was complete.
Cause, from the phone's log: Samsung's Now Bar hid the content (`NOWBAR_KEY_HIDE_CONTENT ... return true`). The
phone's "hide content on the lock screen" setting is on (`lock_screen_allow_private_notifications=0`; it is 1 on the
A27). Our notification is already `VISIBILITY_PUBLIC`, and the Now Bar ignores that. After the setting was changed, the content showed.

Same phone, same day, variant C: the closed Now Bar showed our view with the name, the countdown and the adhan time.
The Gemini colours showed around it. Measured on the phone: Samsung's card is 636 px wide and gives our view 558 px,
so our view cannot cover them. Not seen yet: variant C without the `automation` extra. It needs "Live notifications for
all apps" in Developer options, which was off; it was turned on over adb the same day at 12:42.

Same phone, same day, variant C after that: the Gemini colours are gone. A dark empty circle covered the hours of the
countdown and the end of the adhan time. After a fix the
circle merged into a dark end of the pill, and the countdown and the adhan time were complete. Samsung's card still shows
around the pill.

Same phone, same day, variant D: Youssef saw it and prefers it to C. No screenshot of it was kept.

Same phone, same day at 13:09, variant D attempt 2, on the lock screen: the card is Samsung's own from edge to edge, with
the name, the countdown and the adhan time, and no icon or circle. The space of the icon is empty on the left. Nothing shows
the progress to the adhan. The system reported it as promoted. Not checked: the status bar chip and the Always On Display.

Same phone, same day, variant C: the dark end looked like a separate black patch beside the brown unfilled part. The unfilled
part was then given the same dark colour. Seen: one dark part and one coloured part, with no patch. Youssef wants the dark part
lighter and closer to orange.

Same phone, same day at 13:19, variant D attempt 3, on the lock screen: our moon icon in a circle of the prayer's colour, and
beside it the pill with the name, the countdown, the adhan time and the fill from the right. No black part. Youssef adopted it.
Not checked: the status bar chip, the Always On Display, light mode, the open card after a tap, and the adhan moment. After the
other variants were removed, the app was not run again on the phone.

Same phone, same day at 19:40, after a new install: the card in the shade showed the pill with the name, the countdown and the
adhan time, and the five prayers with their bars and times under it. The closed Now Bar on the lock screen showed only the pill, as before.
Not checked: the adhan moment in the shade, light mode, and the card in the shade when it is collapsed.

Same phone, same day at 19:48: the status bar chip showed "الفجر" with the countdown, in the colour of the prayer. Before that it
showed only the moon. Not checked: the chip at the adhan moment, and with many icons in the status bar.

Same phone, same day at 20:39, the full card of ADR-0005, dark mode, while charging: after the screen was off for 4 s (twice) and 9 s, the
closed Now Bar filled the whole card, with no icon and no dark circle. `am kill` did not end the app while its service ran; without the
service it did, and the circle came back. The shade showed the name, the countdown and the five bars, without the second bar. In a
trial build, the circle showed for a moment after the screen was off for 1 s. Not checked: the adhan moment, light mode, the Always On
Display, the status bar chip with this card, a swipe on the notification, a reboot, a whole day, and the battery.

Same phone, 2027-01-01 at 17:09, the full card on the lock screen at the Maghrib adhan: it showed "حان الآن", and the fill ended in a
straight vertical edge before the rounded left end of the card. A fade on the left was then added. Not seen yet: the card with it, at
the adhan and in the last minutes before it. Youssef also reported the small dark circle on the card while the screen is dim (Always On
Display, or lit by a notification). Seen in a photo the next day, see below.

S25 FE, 2027-01-02, a trial build of commit d0de996 with the dim card, over USB, in dark mode while charging. Before it, the closed card on the
Always On Display had a light grey empty circle on its left. With it, screenshots show no circle on the Always On Display, and no dark circle
1 s after waking. Two other tries failed: the full card on the Always On Display brings the dark circle over the countdown. Not checked:
the status bar chip and the shade with this build, light mode, the adhan moment, a quick off and on, and how it looks to the eye.

Seen on another phone, Galaxy A27 (SM-A276B, One UI 9), 2026-12-31: variant B showed a card with the
countdown, "الظُّهْر" and the adhan time, but under the name "Gemini Intelligence". The system reported it as
promoted. Which surface the screenshot shows was not confirmed.

Same phone, same day, variant C attempt 1: the system reported it as promoted. The countdown view was drawn in
the shade and in the Now Bar on the lock screen, under the Gemini icon. A tap on the Now Bar opened the five
prayers with their bars and times. The status bar chip lost its coloured background. The expanded card in the
shade was not seen.

Same phone, same day, variant C attempt 2: the closed Now Bar showed our view with its background, and only ours
after Samsung's own lines were made invisible. At the adhan it changed to "حان الآن" by itself. The open Now Bar
showed the painted sky and the five prayers; its corners were square, and the fix for that was not seen yet. The
status bar chip took the colour of the prayer. The card in the shade had no background: the system removed it.
Not seen: the change to the next prayer after 10 minutes.

## Phase 1: done checklist

| Check | Result | Date and notes |
|---|---|---|
| Next prayer shows in Now Bar, lock screen and shade | | |
| Full day, switched through all five prayers | Almost | 2027-01-02. Youssef said "almost yes". What was missing is not known yet |
| Came back after a reboot | | |
| Came back after an app update | | |
| Correct after a time or time zone change | | |
| Times match a trusted Egyptian timetable | | |
| Battery after one day (target 1-2% or less) | | |

## Phase 2, step 1: the 4x2 prayer widget

| Check | Result | Date and notes |
|---|---|---|
| Looks right on the home screen, also after a resize | | |
| Looks right on the lock screen through LockStar | | |
| The countdown runs on the lock screen | | |
| "حان الآن" at the adhan, then the next prayer after 10 minutes | | |
| Came back after a reboot | | |

Seen on the Galaxy A27 (SM-A276B, One UI 9), 2026-12-31: the widget looked like the design on the home screen,
the countdown ran and matched the one in the status bar, and the bar of Dhuhr was partly filled. Not tested
there: resize, lock screen, the adhan state, reboot.
Later the same day it also looked right after it was made taller, and showed the area with its city.

## Phase 2, step 2: ring, pill and list widgets

| Check | Result | Date and notes |
|---|---|---|
| Ring (2x2) looks right, also after a resize | | |
| Pill (4x1) looks right, also after a resize | | |
| List (2x3) looks right, also after a resize | | |
| All three on the lock screen through LockStar | | |

Seen on the Galaxy A27 (SM-A276B, One UI 9), 2026-12-31, before the widget settings were added: the ring and
the list looked right on the home screen at their default sizes. The pill was not placed. Not tested there:
resize, lock screen, the adhan state.

## Phase 2, step 3: widget settings

| Check | Result | Date and notes |
|---|---|---|
| The preview matches the widget on the home screen | | |
| Each of the four styles saves and shows | | |
| Two widgets keep different settings | | |
| Settings are kept after a reboot | | |
| The phone's widget list shows a preview, not the app icon | | |

Seen on the Galaxy A27 (SM-A276B, One UI 9), 2026-12-31: the preview matched the widget, all four styles showed in
the preview of the ring, and one colour was saved and showed on the home screen while the other widgets kept their
look. Not tested there: a reboot, the phone's widget list.

## Phase 2, step 4: the app's home screen

| Check | Result | Date and notes |
|---|---|---|
| Looks like the design, with the last prayer above the navigation bar | | |
| The adhan state shows, and ends after 10 minutes with the app open | | |
| After Isha it shows the coming day | | |
| The date shows in the 4x2 widget and on the home screen, and each part can be hidden | | |
| The Hijri date is right, also after an adjustment | | |
| The date changes after midnight | | |

## Phase 2, step 5: the ayah widget

| Check | Result | Date and notes |
|---|---|---|
| The widget looks right on the home screen | Yes | 2026-12-31, Youssef: "تمام". The size was not noted, and the rows below were not reported one by one |
| The text on the phone is the same as in a Madinah Mushaf (a sample) | | |
| Every mark sits correctly and none is cut, at 4x2 and 2x2 | | |
| The longest ayah of each size can be read | | |
| The text grows when the widget is made larger | | |
| The ayah changes about every 5 minutes, and after the phone wakes | | |
| Ayat that belong together show with their numbers, and the source names both ends | | |
| A tap shows another ayah, on the home and lock screen, and only on that widget | | |
| Looks right on the lock screen through LockStar | | |
| The Tanzil link opens from the settings | | |

## Phase 3, step 2: the adhkar screens

| Check | Result | Date and notes |
|---|---|---|
| The counter is saved | Yes | 2026-12-31, Youssef, after a full `flutter run`. A build made before the Kotlin code was added showed the "not saved" message |
| The counter starts again the next day | | |
| The text, the ayat and the footnotes look right | | |
| The dhikr list, the five cards and the bottom bar look like the design | | |
| The message under the title is easy to read and does not get in the way | | |

## Adhan notification, step 1

The first results came from two test buttons in the debug build. Youssef had them removed on 2026-12-31, so the open rows wait for a real adhan.

The first build used the channel's sound. The rows without a result are for the second one, with our own player.

| Check | Result | Notes |
|---|---|---|
| The adhan plays to its end with the screen locked (4:05, Fajr 4:53) | | |
| It keeps playing when the shade is opened, and when the volume is turned down | No | 2026-12-31, Youssef: pulling the shade or lowering the volume stops it. The log shows that the system's own player (`RingtonePlayer`) plays it, so the system also ends it |
| Second build: it keeps playing when the shade is opened | | |
| Second build: the volume keys lower it and it keeps playing | Yes | 2026-12-31, Youssef |
| A phone call stops it | | |
| "إيقاف الصوت" stops the sound and removes the notification | Yes | 2026-12-31, Youssef, third build. In the second one the notification stayed with its button |
| After the adhan ends by itself, the notification stays without the button | | |
| Swiping the notification away stops the sound | | |
| On silent, on vibrate and with Do Not Disturb there is no sound, and the notification comes | | |
| The Now Bar stays as it is | | |
| At a real adhan it comes once, on time, with the app closed | | |
| At Fajr the Fajr recording plays | | |

## Adhan settings, step 2

| Check | Result | Notes |
|---|---|---|
| Each voice plays from the "الأذان" page and stops with a second tap | | |
| Leaving the page or the app stops the voice | | |
| The chosen voice sounds at a real adhan, and its name is in the notification | | |
| Random changes the voice, and Fajr only gets a Fajr recording | | |
| A prayer that is switched off has no notification at its time | | |
| The choices are kept after the app is closed | | |

## Friday, sunrise and Duha

| Check | Result | Notes |
|---|---|---|
| The bars of sunrise and Duha look right | Yes | 2026-12-31, Youssef. He did not say on which screens |
| After Isha on Thursday, Dhuhr is called الجمعة | | |
| The Now Bar counts to sunrise, then Duha, then Dhuhr, and stays visible | | |
| Sunrise and Duha fit in the 4x2, the ring, the pill and the list | | |

## Sunrise and Duha notification

| Check | Result | Notes |
|---|---|---|
| A notification comes at sunrise with the app closed, and names only the time | | |
| A notification comes at Duha, 25 minutes later | | |
| Opened, the Duha one shows the whole hadith, its grading and its source | | |
| Neither has an adhan, and both follow the phone's silent mode | | |
| One that is switched off does not come | | |

## Phase 3, steps 3 to 5: hourly dhikr, widget, Now Bar button

| Check | Result | Notes |
|---|---|---|
| A dhikr comes at the start of the hour with the app closed and the screen off | | 2026-12-31: a test build set to 21:45 posted it at 21:45, read through adb. Screen and app state not noted |
| "نسخ" copies the text with its source, and the phone says so | | |
| The next one replaces it, and there is never more than one | | |
| It follows silent mode and Do Not Disturb | | |
| Closed, the grading can be read. Opened, the whole text and the source show, also for a long one | | |
| A tap opens its chapter, with the app closed and with it open | | |
| Switched off, it goes away and none comes at the next hour | | |
| After a reboot it comes again | | |
| The Now Bar stays visible and separate while this notification is there, also with the adhan or Duha one | | 2026-12-31, read through adb: the phone put both in one automatic group. The Now Bar kept its promoted flag. How it looks was not checked |
| A night with it on: the battery use is acceptable | | |
| The widget looks right at 4x2 and 2x2, and its chapter, source and grading can be read | | |
| The ayah widget looks as it did before | | |
| A tap on the widget brings another dhikr, and only on that widget | | |
| The button shows in the Now Bar or in the shade, 15 to 60 minutes after an adhan | | |
| The morning button shows until sunrise, and the evening one until Maghrib | | |
| With the button the Now Bar keeps its look and its countdown. If not, the button is removed | | |

## Virtue of the prayer

| Check | Result | Notes |
|---|---|---|
| Closed, the adhan notification shows the start of the hadith and its grading | | |
| "نسخ" and "مشاركة" show beside "إيقاف الصوت", and give the whole text with its source | | |
| A tap opens the hadith, with the app closed and with it open. The adhan keeps playing | | |
| The same for the Duha notification, and "مشاركة" for the hourly dhikr | | |
| The new app icon looks right on the home screen, also with themed icons | | |
| Opened, the adhan notification shows the whole hadith, its grading and its source | | |
| The hadith stays the same when the adhan ends | | |
| The stop button still works | | |
| On Friday it is about the Friday prayer | | |
| With the adhan of a prayer off and its hadith on, the hadith comes alone and without a sound | | |
| With the hadith of a prayer off, the adhan comes without it | | |

## Precise location

Seen on the S25 FE, 2026-12-31, with the approximate location: the saved place was 1.9 km from the real one, and the
area name was wrong. "تحديث" said the place was updated, and nothing had changed.

| Check | Result | Notes |
|---|---|---|
| The app asks for the precise location, and the area name becomes right | Yes | S25 FE, 2026-12-31. Confirmed by Youssef |
| "تحديث" says "مكانك زي ما هو" when nothing changed | | |
| Without internet "تحديث" says that the name was not found, and the old name stays | | |

## Phase 4, step 1: the Mushaf

| Check | Result | Notes |
|---|---|---|
| The pages look like a printed Madinah Mushaf: a sample, with 1, 2, 50, 262, 451 and 604 | | |
| Every sign is clear and none is cut, and the text is large enough to read | | |
| The status bar hides while reading. A tap shows it with the buttons, another hides them, and the page does not move | | |
| The camera covers no word | | |
| The dark and the light page are comfortable, and the choice stays after the app is closed | | |
| The share button opens the phone's list with the picture of the page, and it arrives clear in WhatsApp | | |
| A long press on any word opens the tafsir of its ayah, and the ayah has another colour until it closes | Yes | S25 FE, 2027-01-02. Youssef tried the tafsir and sharing, and said that both work |
| The button opens the tafsir of the whole page, and it is easy to read | | |
| Each of the five other tafsirs downloads with its progress, and then opens without the internet | | His screenshot of 2027-01-02 shows that none of the five was downloaded yet |
| Without the internet a download says so, and the tafsir that was open stays | | |
| The chosen tafsir is still chosen after the app is closed | | |
| A large tafsir opens quickly and scrolls smoothly: الطبري, a page of Al-Baqarah | | His screenshot of 2027-01-02 shows that none of the five was downloaded yet |
| Copying and sharing a tafsir give the whole text with its title and source in WhatsApp | Yes | S25 FE, 2027-01-02. Youssef tried the tafsir and sharing, and said that both work |
| "الصورة بس" shares only the picture, and "الصورة مع نص الورد" shows the text under it in WhatsApp, as its caption | Yes | S25 FE, 2027-01-02. Youssef tried the tafsir and sharing, and said that both work |
| On Friday between Fajr and Dhuhr the text ends with the line about Al-Kahf, and at no other time | | |
| Search finds a word typed in today's spelling, and quickly while typing | Yes | S25 FE, 2027-01-02. Youssef said that search and bookmarks work well |
| A tap on a result opens its page with the ayah in another colour, and it goes when the page is turned | | |
| A bookmark's colour is clear behind the number of the ayah, on the dark and on the light page | Yes | S25 FE, 2027-01-02. Youssef said that search and bookmarks work well |
| The bookmarks are still there after the app is closed, and one can be removed from the list and from the ayah | Yes | S25 FE, 2027-01-02. Youssef said that search and bookmarks work well |
| A shared picture shows no bookmark | | |
| After a search or a bookmark, "أكمل من حيث وقفت" still opens the page where he was reading | | |
| Leaving the page brings the status bar back, with the Now Bar chip | | |
| Turning pages is smooth, and the next page shows at once | | |
| A surah, a juz and a page number open the right page | | |
| After the app is closed, "أكمل من حيث وقفت" opens the same page | | |
| Back goes from the page to the list, and then to the prayer page | | |
| The Now Bar stays as it is | | |

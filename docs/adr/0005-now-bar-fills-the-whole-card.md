# ADR-0005: The closed Now Bar fills the whole card, with a service that hears the screen

**Accepted 2026-12-31 by Youssef**, after seeing it on the S25 FE. It replaces [ADR-0003](0003-now-bar-uses-samsungs-card.md).

## Decision

- The closed Now Bar has no icon. Samsung's card is the background, and a light fills it from the right until the adhan. The name is
  on the right, and the countdown with the adhan time on the left.
- `NowBarService`, a foreground service, keeps the app alive with the Now Bar's own notification. It posts the plain card when the
  screen goes off, and the full card 0.3 s after the screen goes on.
- The card in the shade shows the name, the countdown and the five bars. It has no second bar.

## Why

- Youssef asked for the look in a photo of another phone: no icon, no black circle, and a fill that reaches the ends of the card.
- Samsung builds its card again each time the screen goes on. If the full card (`nowbarRemoteView`) is already posted then, Samsung
  draws a dark circle over it. If the plain card is there first, the circle stays clear.
- Phone testing showed that the service is needed: when Android ended the app, the circle came back and covered the countdown.

## Consequences

- The app always runs a service, and asks for `FOREGROUND_SERVICE_SPECIAL_USE`. Its use of the battery was not measured.
- After the screen goes on, the plain card shows for a moment. If the screen was off for only about a second, the dark circle can show
  for a moment too, because Android reports the screen about a second late.
- Samsung cuts our view 13dp to 15dp before the ends of the card. The light fades out on the right, so the cut does not show there. On
  the left the cut showed at the adhan (seen on the S25 FE, 2027-01-01). Since 2027-01-02 the light also fades out over the left fifth
  of the view (`widget/FillFade.kt`). Not verified on the phone.
- On the Always On Display Samsung draws the place of the icon as a light grey circle, whatever colour we send. Since 2027-01-02
  a third card, the dim one, waits while the screen is off: its icon has the grey of Samsung's card and covers the circle. The grey
  was matched on the S25 FE, so a One UI update can make the circle show faintly again.
- If Android refuses to start the service, the plain card stays. It has no progress on the lock screen.
- The undocumented keys are still all in `SamsungExtras.kt`. Without them, the standard Live Update stays.

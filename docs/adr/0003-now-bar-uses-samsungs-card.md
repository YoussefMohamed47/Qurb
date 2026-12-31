# ADR-0003: The closed Now Bar is a pill inside Samsung's own card

**Superseded 2026-12-31 by [ADR-0005](0005-now-bar-fills-the-whole-card.md).** Accepted the same day by Youssef, after seeing it on the S25 FE.

## Decision

The closed Now Bar is variant D: Samsung's own card, our small icon in a circle of the prayer's colour, and beside it a pill that fills
from the right until the adhan. Variants A, B and C were removed from the app, with the screen that chose between them.

## Why

- Youssef wanted the card to use all of its space, to fill like C, and to have no black part.
- In C, Samsung draws a dark icon circle over our view, so the end of the pill had to be dark.
- Samsung does not let our view reach the edges of its card, so the fill is a pill inside the card and not the whole card.

## Consequences

- The view depends on undocumented Samsung keys, all in `SamsungExtras.kt`. Without them, the standard Live Update stays.
- The `automation` extra, which draws the Gemini colours, is sent only when "Live notifications for all apps" is off in the developer
  options.

The findings and the attempts are in [PHASE_1_PLAN.md](../PHASE_1_PLAN.md).

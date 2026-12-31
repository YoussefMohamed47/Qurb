# ADR-0001: Native Kotlin owns the Now Bar, alarms and prayer times

- **Status:** Accepted. Set by the PRD ("Tech direction").
- **Context:** The Now Bar must stay visible all the time, including after a reboot and when the app
  is closed. The Flutter engine is not running then.
- **Decision:** The notification, alarms, receivers, location checks and widgets are Kotlin, and read
  from native storage. Flutter provides the screens and talks to Kotlin through a platform channel.
- **Consequence:** Prayer times must be calculated in Kotlin, because alarms need them with no Flutter
  engine. Flutter gets them through the channel, so the two sides can never disagree. This logic is
  tested with JVM unit tests, not Dart tests.

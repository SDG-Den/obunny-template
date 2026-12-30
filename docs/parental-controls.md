# Parental controls

The Timelock page sets a global daily screen-time limit and per-application
limits. The configuration is written to `/etc` and a small system service
tracks the current day, the active application and the elapsed time.

Enforcement is notification-based and never hard-closes an application. The
strictness dropdown selects the tone of the reminder:

- `gentle` sends one warning before the limit and one notice at the limit.
- `balanced` adds a critical reminder after the grace period.
- `strict` sends critical reminders and repeats them after the grace period.

The warning lead time and grace period are configurable. The tracker stores
daily state under `~/.local/state/obunny/timelock.json` and resets it when the
date changes.

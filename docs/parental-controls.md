# Parental controls

The Timelock page sets a global daily screen-time limit and per-application
limits. The configuration is generated into the Nix store and a root-owned
system service tracks the configured child account only.

The service reads logind session state and skips ticks when the child has no
active session, when the screen is locked, or when a sleep or hibernate gap is
observed. Idle screen time still counts. The child can unlock the Obunny lock
screen without a password.

For per-application limits the helper queries the session's pinned Mango with
`mmsg get all-clients` and matches the JSON `appid` values of open applications.
Time counts while a configured application is open, not only while it is
focused, so moving focus to the top bar or another app does not pause its timer.
Matching is exact on the reported `appid`.

Global and per-application state is root-owned under
`/var/lib/obunny-timelock/<child>.json`, mode `0600`, and resets at the local date
change. The tracker records a configuration hash and clears notification state
when limits change.

Enforcement is notification-based and never hard-closes an application.
Strictness selects the behavior:

- `gentle` sends a warning before the limit and a notice at the limit with no
  locking.
- `balanced` adds a critical limit notice and requests a screen lock through
  `loginctl lock-session` after the grace period while the limit remains
  exceeded. After an unlock it waits a short save window before re-locking.
- `strict` requests the lock at the limit and repeats critical reminders while
  over the limit, with the same post-unlock save window.

The lock screen is started by the swayidle logind lock listener and runs the
Obunny lock helper, which sets and clears the logind `LockedHint` so locked time
is not counted. Applications stay open through both notifications and locks.

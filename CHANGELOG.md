# Changelog

## 0.1.0

Initial release.

- Taint-safe gear checker: harvests data from manual inspects only, never calls
  `NotifyInspect` itself (keeps manual inspect working on Anniversary).
- Roster checklist with per-player status (unchecked / stale / clean / flagged)
  and progress summary.
- Flags missing enchants on the standard TBC slots and empty gem sockets.
- Captures talent spread (e.g. `Holy 5/14/42`), shown per player; flags players
  with no talent points spent.
- Click-to-target rows (secure) for quick manual inspecting.
- "Whisper flagged" to notify players of their issues.
- Persistent capture cache with configurable staleness TTL.
- Minimap / LibDataBroker launcher.
- English and German locales.

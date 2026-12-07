# Sawbar

Tiny one-button saw-dodging games that live in your macOS menu bar. Open it, play a round, close it. A calmer alternative to doomscrolling.

| Game  | Input (Space / ↑ / click) |
|-------|---------------------------|
| Jump  | Jump over low saws, stay under high ones |
| Flip  | Flip gravity between floor and ceiling |
| Orbit | Reverse direction around the ring |

Closing the menu pauses the game. Best scores are stored locally in `UserDefaults`.

## Requirements

macOS 26 or later, Xcode 26+ (Swift 6.2).

## Build and run

```sh
swift run                  # quick dev run
swift test                 # game logic tests
./scripts/bundle.sh        # builds build/Sawbar.app
open build/Sawbar.app
```

Optional: `BUNDLE_ID=com.you.sawbar VERSION=1.0.0 ./scripts/bundle.sh`.

## Privacy

Sawbar makes no network requests, collects no telemetry and needs no permissions.

## Adding a game

Implement `SawGame` in `Sources/ArcadeCore/Games.swift`, add a case to `GameKind`, add a test. The renderer draws any game from `player`, `saws` and `guides`.

## License

MIT. Sawbar is an original project and is not affiliated with or endorsed by any other game or its publisher.

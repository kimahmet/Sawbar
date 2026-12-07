# Sawbar

Tiny one-button saw-dodging games that live in your macOS menu bar. Open it, play a round, close it. A calmer alternative to doomscrolling.

![Sawbar's three games: Jump, Flip and Orbit](docs/screenshot.png)

| Game  | Input (Space / ↑ / click) |
|-------|---------------------------|
| Jump  | Jump over low saws, stay under high ones |
| Flip  | Flip gravity between floor and ceiling |
| Orbit | Reverse direction around the ring |

Closing the menu pauses the game. On first launch Sawbar asks whether to open at login; change it any time with the checkbox in its window. Best scores are stored locally in `UserDefaults`.

## Install

Paste into Terminal:

```sh
curl -fsSL https://raw.githubusercontent.com/kimahmet/Sawbar/main/install.sh | bash
```

This downloads the latest release into `/Applications` (or `~/Applications`) and opens it. Run it again to update. The app is ad-hoc signed and not notarized, so the script clears the macOS download flag. Read [`install.sh`](install.sh) first if you prefer. Or download `Sawbar.zip` from [Releases](https://github.com/kimahmet/Sawbar/releases).

Uninstall: quit Sawbar and delete `Sawbar.app`.

## Requirements

macOS 26 or later. Building needs Xcode 26+ (Swift 6.2).

## Build and run

```sh
swift run                  # quick dev run
swift test                 # game logic tests
./scripts/bundle.sh        # builds build/Sawbar.app and build/Sawbar.zip
open build/Sawbar.app
```

Optional: `BUNDLE_ID=com.you.sawbar VERSION=1.0.0 ./scripts/bundle.sh`.

## Privacy

Sawbar makes no network requests, collects no telemetry and needs no permissions.

## Adding a game

Implement `SawGame` in `Sources/ArcadeCore/Games.swift`, add a case to `GameKind`, add a test. The renderer draws any game from `player`, `saws` and `guides`.

## License

MIT. Sawbar is an original project and is not affiliated with or endorsed by any other game or its publisher.

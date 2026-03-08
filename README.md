# LyricBar

A native macOS app that shows time-synced Spotify lyrics in a floating glassmorphism overlay.

![macOS 15+](https://img.shields.io/badge/macOS-15%2B-blue)
![Swift 5.9](https://img.shields.io/badge/Swift-5.9-orange)

## Features

- **Time-synced lyrics** — lyrics scroll in real-time with Spotify playback
- **Glassmorphism overlay** — floating translucent panel that stays on top of all windows
- **Album artwork** — shows cover art alongside track info
- **LRCLIB integration** — fetches synced lyrics from the free LRCLIB API (no API key needed)
- **Fully resizable** — drag any edge or corner to resize, position and size persist across launches
- **Menu bar app** — lives in your menu bar with no dock icon
- **Customizable** — font size, overlay opacity, number of lyric lines, launch at login
- **Plain lyrics fallback** — shows scrollable plain text when synced lyrics aren't available

## Install

1. Download `LyricBar.dmg` from the [latest release](../../releases/latest)
2. Drag LyricBar to Applications
3. Open LyricBar — it appears in your menu bar as a music note icon
4. Grant Automation permission when prompted (System Settings > Privacy & Security > Automation)
5. Play a song in Spotify

## Screenshots

The overlay shows the current lyric highlighted with surrounding context lines, with a glassmorphism blur effect behind it.

## Controls

| Action | How |
|-|-|
| Move overlay | Drag anywhere on the window |
| Resize | Drag any edge or corner |
| Hide overlay | Hover and click the X button, or use the menu bar |
| Show overlay | Click the menu bar icon > Show/Hide Lyrics |
| Settings | Click the menu bar icon > Settings |
| Quit | Click the menu bar icon > Quit LyricBar |

## Settings

- **Lyric lines** — number of visible lines (3-9)
- **Font size** — adjust lyric text size (12-24pt)
- **Opacity** — overlay transparency (30-100%)
- **Launch at login** — start automatically when you log in

## How it works

1. Polls Spotify every 0.5s via compiled AppleScript (no process spawn overhead)
2. On track change, fetches lyrics from [LRCLIB](https://lrclib.net) (exact match, then fuzzy search with duration matching)
3. Binary search on timestamps to find the current lyric line
4. Caches lyrics for ~50 recent tracks

## Build from source

Requires [XcodeGen](https://github.com/yonaskolb/XcodeGen) and Xcode with macOS 15+ SDK.

```bash
git clone https://github.com/ImNyx4/lyricbar.git
cd lyricbar
xcodegen generate
xcodebuild -project LyricBar.xcodeproj -scheme LyricBar -destination 'platform=macOS'
```

To build a DMG: `./build-dmg.sh` (requires the [shared dmg-builder](https://github.com/ImNyx4/dmg-builder))

## License

MIT

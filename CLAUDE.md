# LyricBar

macOS Spotify lyrics overlay app.

## Build
```
xcodegen generate && xcodebuild -project LyricBar.xcodeproj -scheme LyricBar -destination 'platform=macOS'
```

## Test
```
xcodebuild test -project LyricBar.xcodeproj -scheme LyricBarTests -destination 'platform=macOS'
```

## Release
```
./build-dmg.sh
```

## Architecture
- **App type**: LSUIElement (menu bar only, no dock icon), macOS 15+, Swift 5.9
- **Data flow**: Timer (0.5s) -> SpotifyService (compiled NSAppleScript) -> LyricsViewModel -> FloatingLyricsView (NSPanel)
- **Lyrics source**: LRCLIB API (free, no auth) with LRU cache (~50 tracks)
- **Window**: NSPanel with NSVisualEffectView (.hudWindow) glassmorphism

## Key files
| File | Purpose |
|-|-|
| `LyricBar/Services/SpotifyService.swift` | Compiled NSAppleScript polling, 0.5s timer |
| `LyricBar/Services/LyricsService.swift` | LRCLIB fetch + LRC parse + cache |
| `LyricBar/Helpers/LRCParser.swift` | Parse "[mm:ss.xx] text" -> [LyricLine] |
| `LyricBar/ViewModels/LyricsViewModel.swift` | Combine pipelines, binary search currentLineIndex |
| `LyricBar/Views/FloatingLyricsView.swift` | Synced lyrics display with distance-based styling |
| `LyricBar/Controllers/FloatingWindowController.swift` | NSPanel setup, glassmorphism, position persistence |
| `LyricBar/Controllers/MenuBarController.swift` | NSStatusItem + menu |
| `LyricBar/Views/SettingsView.swift` | Font size, opacity, line count, launch-at-login |

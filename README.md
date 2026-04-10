# MirrorOn

MirrorOn is a macOS menu bar utility built with Swift and SwiftUI.

It has one job:

- When an external monitor is connected, toggle whether it mirrors the built-in display.
- Expose the same action through a global shortcut.

Default shortcut: `Control + Command + M`

## Requirements

- macOS 14 or later
- Xcode 26 or later

## Open In Xcode

```bash
open MirrorOn.xcodeproj
```

## Build a DMG

```bash
./scripts/build_dmg.sh
```

The script creates:

- `dist/build/MirrorOn.app`
- `dist/MirrorOn.dmg`

## Command Line Build

```bash
xcodebuild -project MirrorOn.xcodeproj -scheme MirrorOn -configuration Debug build
```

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

## Publish on GitHub

This repository includes a GitHub Actions workflow at `.github/workflows/release.yml`.

- Pushing a tag like `v1.0.0` builds the app on GitHub Actions and uploads `MirrorOn-v1.0.0.dmg` to a GitHub Release automatically.
- Running the workflow manually from the Actions tab builds the DMG and stores it as a workflow artifact for download.

Example release flow:

```bash
git tag v1.0.0
git push origin v1.0.0
```

## Distribution Note

The current build is suitable for sharing through GitHub Releases, but it is not notarized with Apple yet.

- The app is ad hoc signed for packaging.
- macOS Gatekeeper may warn external users when they try to open it.
- For smooth public distribution, the next step is adding `Developer ID` signing and notarization.

## Command Line Build

```bash
xcodebuild -project MirrorOn.xcodeproj -scheme MirrorOn -configuration Debug build
```

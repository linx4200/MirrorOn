# Development Guide

MirrorOn is a macOS menu bar utility built with Swift and SwiftUI.

## Requirements

- macOS 14 or later
- Xcode 26 or later

## Open In Xcode

```bash
open MirrorOn.xcodeproj
```

## Command Line Build

```bash
xcodebuild -project MirrorOn.xcodeproj -scheme MirrorOn -configuration Debug build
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

## Project Layout

- `Sources/MirrorOn`: app source code
- `Support`: app metadata and icon resources
- `scripts/build_dmg.sh`: local packaging script
- `.github/workflows/release.yml`: release automation

## Icon Assets

MirrorOn already ships with separate assets for the app bundle and the menu bar:

- `Support/AppIcon-source.png`: source artwork used for documentation and export
- `Support/AppIcon.icns`: application icon referenced by `Support/Info.plist`
- `Support/StatusBarIcon.png`: template image used in the macOS status bar
- `Support/StatusBarIcon-preview-dark.png`: dark-background preview for the menu bar icon
- `Support/StatusBarIcon-preview-light.png`: light-background preview for the menu bar icon

The app icon is configured through `CFBundleIconFile` in `Support/Info.plist`, and the menu bar icon is loaded in `Sources/MirrorOn/AppDelegate.swift`.

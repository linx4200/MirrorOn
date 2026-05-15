# MirrorOn

<p align="center">
  <img src="Support/AppIcon-source.png" alt="MirrorOn icon" width="128">
</p>

[English](README.md) | [简体中文](README.zh-CN.md)

MirrorOn is a lightweight macOS menu bar utility for quickly toggling whether your external display mirrors your built-in display.

- Lives in the menu bar
- Toggles mirroring with one click
- Supports a global shortcut

Default shortcut: `Control + Command + M`

## Download

Download the latest DMG from this repository's GitHub Releases page.

## How It Works

When an external monitor is connected, MirrorOn lets you switch between:

- Mirroring the built-in display
- Using the external display without mirroring

You can trigger the same action from the menu bar or with the global shortcut.

## Opening the Downloaded App on macOS

If you download `MirrorOn.dmg` from GitHub and macOS blocks the app, that is expected for the current unsigned release.

You can open it with one of these methods:

1. Open the DMG and drag `MirrorOn.app` into `Applications`.
2. In Finder, go to `Applications`.
3. Right-click `MirrorOn.app` and choose `Open`.
4. Click `Open` again in the confirmation dialog.

If macOS still prevents launch:

1. Open `System Settings`.
2. Go to `Privacy & Security`.
3. Scroll to the security section near the bottom.
4. Click `Open Anyway` for `MirrorOn`.

Only do this if you downloaded the app from a source you trust, such as this repository's GitHub Releases page.

## Distribution Note

The current build is suitable for sharing through GitHub Releases, but it is not notarized with Apple yet.

- The app is ad hoc signed for packaging.
- macOS Gatekeeper may warn external users when they try to open it.
- For smooth public distribution, the next step is adding `Developer ID` signing and notarization.

## For Developers

Development, build, packaging, and release details live in [DEVELOPMENT.md](DEVELOPMENT.md).

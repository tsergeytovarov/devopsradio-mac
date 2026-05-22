# DevOpsRadio for macOS

Native menu-bar client for [devopsradio.ru](https://devopsradio.ru/) — AI-generated ambient radio for focus. Brutalist CLI-style design matching the upstream site.

[![CI](https://github.com/tsergeytovarov/devopsradio-mac/actions/workflows/ci.yml/badge.svg)](https://github.com/tsergeytovarov/devopsradio-mac/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/tsergeytovarov/devopsradio-mac?include_prereleases&sort=semver)](https://github.com/tsergeytovarov/devopsradio-mac/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

## What is this?

A lightweight macOS app that lives in your menu bar. Press a global hotkey, click a widget, or toggle from the popup — the stream starts. ASMR layers (keyboard, cafe) mix on top of the main track. Schedule it to auto-start at 9 AM on weekdays. Everything Russian or English, follows your system locale.

Distributed as an ad-hoc-signed DMG. No Apple Developer Program account needed.

## Features

- 🎵 **Play / stop** the live stream from your menu bar.
- 🎚️ **Independent volume** for the main stream and ambient layers.
- ⌨️ **Keyboard ASMR** and ☕ **Coffee shop ambience** loop layers.
- ⏰ **Auto on/off schedule** (e.g., 9–18 on weekdays, weekday picker, locale-aware names).
- ⌨️ **Global hotkeys**, rebindable (default `⌃⌥Space` for play/stop).
- 🎛️ **Media-key support** (Play/Pause from keyboard, Now Playing on Lock Screen / Control Center).
- 🖥️ **Desktop widget** (Small / Medium) with LIVE status, listener count, uptime, and a one-tap play/stop button.
- 🔗 **URL scheme** `devopsradiomac://play | stop | toggle` for Shortcuts, Alfred, Stream Deck integration.
- 🚀 **Launch at login** (toggle in Settings → Startup).
- 🌐 **Russian + English UI**, follows the system language.
- 🎨 **Brutalist CLI aesthetic** — dark background, mono font, ASCII volume bars, `[x]/[ ]` checkboxes.

## Install

### Homebrew Cask (recommended)

```bash
brew tap tsergeytovarov/devopsradio-mac https://github.com/tsergeytovarov/devopsradio-mac
brew install --cask devopsradio
```

The cask downloads the latest signed-ad-hoc DMG from GitHub Releases, extracts the app, and places it in `/Applications`. To update:

```bash
brew update && brew upgrade --cask devopsradio
```

### From Releases (manual)

1. Download the latest `DevOpsRadio-vX.Y.Z.dmg` from [Releases](https://github.com/tsergeytovarov/devopsradio-mac/releases/latest).
2. Open the DMG, drag `DevOpsRadio.app` to `/Applications`.
3. **First launch:** right-click → **Open** → confirm. Required because the app is not signed with an Apple Developer ID. One-time prompt.
4. Click the radio icon in the menu bar.

> If you see *"DevOpsRadio is damaged and can't be opened"*:
> `xattr -dr com.apple.quarantine /Applications/DevOpsRadio.app`

### From source

Requirements: macOS 14+, Xcode 15+, [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```bash
brew install xcodegen create-dmg
git clone https://github.com/tsergeytovarov/devopsradio-mac.git
cd devopsradio-mac
make run        # Debug build, launches the app
make test       # Run XCTest suite (10 tests)
make release    # Builds + ad-hoc signs + packages DMG into dist/
```

## Usage

### Menu bar

Click the radio icon → popup opens with:
- Status indicator (`LIVE` / `OFF` / `RECONNECTING…`) and listener count.
- Big Play / Stop button.
- Main volume slider (ASCII `▓▓▓▓░░░░` style, drag to set).
- Two ambient toggles (Keyboard ASMR, Cafe Ambience) — only active while the main stream plays.
- ASMR volume slider, applies to both layers.
- Settings… / Quit.

### Widget

Right-click on the desktop → **Edit Widgets** → search **DevOpsRadio** → drag Small or Medium onto your desktop.

- **Small:** status row + big Play/Stop button + brand caption.
- **Medium:** status row with uptime ticker + Play/Stop button + brand caption.

Tap the button anywhere — the host app receives a `devopsradiomac://toggle` URL and toggles playback. If the host isn't running, it gets launched first (~1–2 s).

> **Note:** the widget shows the server's stream status (broadcast is live), not your local player state. With no App Group entitlement (deliberate constraint), the widget can't observe the host's `isPlaying`.

### Global hotkeys

Defaults: `⌃⌥Space` (Control-Option-Space) → play/stop. Keyboard ASMR and Cafe ASMR toggle keys are unbound by default — set them in Settings → Hotkeys.

### URL scheme

Trigger playback from anywhere — terminal, Shortcuts, Alfred, Stream Deck, Keyboard Maestro:

```bash
open "devopsradiomac://play"
open "devopsradiomac://stop"
open "devopsradiomac://toggle"
```

If the host app is running, the action is instant. If not, the host is launched first, then the action runs (~1–2 s).

### Schedule

Settings → Schedule → flip **Enable schedule**, pick start/stop times, choose weekdays. The app:
- Auto-starts the stream at the start time.
- Auto-stops at the stop time.
- Recomputes the next event on system sleep/wake.

### Launch at login

Settings → Startup → flip **Launch at login**. The app registers with `SMAppService.mainApp`; the entry appears under *System Settings → General → Login Items*. Disabling it from either place keeps the two in sync.

## Develop

Project structure:

```
App/             — host (menu bar) Swift sources
  Settings/      — Settings tabs (Hotkeys, Schedule, Startup, About)
  Tests/         — XCTest unit tests
  Views/         — custom brutalist controls (ASCIIVolumeBar, ASCIICheckbox, BrutalTimeField)
  Resources/     — Info.plist, entitlements, app icon
Widget/          — widget extension
Shared/          — code & resources used by both targets
  Resources/Localizable.xcstrings — String Catalog (en + ru)
docs/superpowers/ — design specs, implementation plans, decision history
scripts/         — build / codesign / DMG / icon-generator
.github/workflows/ — CI (PR + main builds) and release (tag push → DMG)
```

Build with:

```bash
make build      # Debug build
make test       # Unit tests
make release    # Release DMG into dist/
make clean      # Wipe build/dist/xcodeproj
```

The Xcode project is generated by `xcodegen` from `project.yml` — never edit `.xcodeproj` by hand.

### Tech stack

- Swift 5.9, SwiftUI, `MenuBarExtra` (macOS 14+).
- `AVFoundation` (AVPlayer for main stream, AVAudioPlayer for looping ASMR).
- `MediaPlayer` (`MPNowPlayingInfoCenter`, `MPRemoteCommandCenter`) for media keys.
- `ServiceManagement` (`SMAppService.mainApp`) for launch-at-login.
- `WidgetKit` + `Link(url:)` for the widget (URL scheme delivery to host).
- [`KeyboardShortcuts`](https://github.com/sindresorhus/KeyboardShortcuts) for global hotkeys.
- XcodeGen, GitHub Actions, `create-dmg`.

### Tests

10 unit tests covering Icecast JSON parsing (single object / array source / missing source) and Schedule next-event math. `make test`.

## Known limitations

- **Widget doesn't observe host state.** Shows server's stream status. Toggle button is fire-and-forget. App Group IPC requires Apple Developer Team — deliberate scope cut.
- **First-launch friction.** Without Developer ID signing + notarization, Gatekeeper requires right-click → Open the first time.
- **Some library strings not translated.** The `KeyboardShortcuts` recorder shows English ("Record Shortcut") even in Russian locale.

## Credits

DevOpsRadio is created by [@boombick](https://andrey.sinits.in) (Andrey Sinitsyn). This is an unofficial native macOS client — the stream, music, and brand belong to the original author.

This client is built and maintained by [@tsergeytovarov](https://github.com/tsergeytovarov).

## License

[MIT](LICENSE). Use it, fork it, ship it.

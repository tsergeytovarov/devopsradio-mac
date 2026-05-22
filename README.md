# DevOpsRadio for macOS

Native menu bar app for [devopsradio.ru](https://devopsradio.ru/) — AI-generated ambient radio for focus.

## Features

- Play / stop the live stream from your menu bar
- Independent volume for the main stream and ambient layers
- Keyboard ASMR layer
- Coffee shop ambience layer
- Auto on/off schedule (e.g., 9–18 on weekdays)
- Global hotkeys (rebindable)
- Media-key support (Play/Pause from keyboard, Now Playing on Lock Screen / Control Center)
- Launch at login (toggle in Settings → Startup)
- Russian + English UI (follows system language)
- Brutalist CLI-style design matching [devopsradio.ru](https://devopsradio.ru)
- Desktop widget (Small / Medium) with LIVE status, listener count, and Play / Stop toggle
- URL scheme `devopsradiomac://play`, `devopsradiomac://stop`, `devopsradiomac://toggle` for integration with Shortcuts, Alfred, etc.

## Install

### From Releases (recommended)

1. Download the latest `DevOpsRadio-x.y.z.dmg` from [Releases](../../releases/latest).
2. Open the DMG and drag `DevOpsRadio.app` to your Applications folder.
3. **First launch:** right-click the app → **Open** → confirm. This is required because the app is not signed with an Apple Developer ID. You only need to do this once.
4. Click the radio icon in your menu bar.

> If you get *"DevOpsRadio is damaged and can't be opened"*, run in Terminal:
> `xattr -dr com.apple.quarantine /Applications/DevOpsRadio.app`

### From source

Requirements: macOS 14+, Xcode 15+, [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```bash
git clone https://github.com/<you>/devopsradio-mac.git
cd devopsradio-mac
make run
```

## Disclaimer

DevOpsRadio is created by [@boombick](https://andrey.sinits.in). This is an unofficial native client; the stream and brand belong to the original author.

## License

MIT — see [LICENSE](LICENSE).

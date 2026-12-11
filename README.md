# LibbyMenuBar (macOS)

A native macOS menu bar wrapper for Libby audiobook playback.

LibbyMenuBar is a compact `MenuBarExtra` app that embeds the Libby web app (`https://libbyapp.com`) with persistent login, quick rewind, global hotkeys, and an optional live transcript.

## Included now

- Menu bar app (`MenuBarExtra`) with compact player popover
- Embedded Libby web app with persistent `WKWebView` session (login persists across launches)
- Quick rewind controls (`-5s`, `-10s`, `-15s`) via `webView.evaluateJavaScript`
- Global shortcuts (work while you are in other full-screen apps):
  - `Option+Shift+5`: rewind 5s
  - `Option+Shift+0`: rewind 10s
  - `Option+Shift+9`: rewind 15s
- Transcript panel (beta): live speech-to-text from microphone with timestamps (Carbon hotkeys + Apple Speech)

## Important transcript note

Libby does not generally provide a built-in full transcript for audiobooks.

This app's transcript mode is a best-effort live capture using your Mac microphone and Apple's Speech Recognition APIs. It's useful for "what did I just hear?" moments, but it is not guaranteed to be exact.

## Requirements

- macOS 13+ (Ventura or later)
- Xcode 16+ or Swift 5.10+
- Active Libby account (via your library)

## Download

Download **LibbyMac-…-macOS.zip** from [Releases](https://github.com/elliotreich/libby-mac/releases). The app supports Apple silicon and macOS 13 or later.

1. Unzip the archive and drag **LibbyMac.app** into **Applications**.
2. Open LibbyMac. In the warning, click **Done**, then go to System Settings → Privacy & Security and click **Open Anyway**.
3. Sign in to Libby with your own library card. The release includes no account or library login data.

The optional transcript feature requests microphone and speech recognition access when first used. The required privacy descriptions are included in the app bundle.

## Build & Run

```bash
git clone https://github.com/elliotreich/libby-mac.git
cd libby-mac

# Option 1: Xcode (recommended)
open Package.swift
# Select the LibbyMac scheme and Run

# Option 2: SwiftPM
swift build -c release
.build/release/LibbyMac

# Then click the menu bar icon (books.vertical) to open the compact player
```

## Tests

No automated test suite yet. Verification is manual + `swift build`:

```bash
swift build
# launch and check: menu bar appears, Libby login persists, rewind buttons, global hotkeys, transcript panel
```

Logic is thin (hotkey registration, WebView rewind) — future `Tests/` could cover hotkey ID mapping without needing a real Libby session.

## Maintenance

- **Hotkeys:** Carbon `RegisterEventHotKey` in `Sources/LibbyMac/HotKeyManager.swift` — `Option+Shift+5/0/9`. Change `kVK_ANSI_*` there.
- **WebView:** `LibbyWebView.swift` — persistent `WKWebsiteDataStore`, rewind via JS. Update `https://libbyapp.com` URL there if Libby changes.
- **Transcript:** `TranscriptManager.swift` — Apple Speech. The bundled `Resources/Info.plist` includes the microphone and speech recognition usage descriptions required by macOS.
- **Updates:** `git pull && swift build -c release` — no migrations.

## Release build

Run `./scripts/build-release.sh` to create a signed app bundle and ZIP archive. It prints the archive's SHA-256 checksum.

## License

MIT License — see [LICENSE](LICENSE).

## Acknowledgments

Libby is a service of OverDrive. This is an independent wrapper and is not affiliated with OverDrive.

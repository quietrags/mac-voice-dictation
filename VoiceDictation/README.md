# Voice Dictation

Push-to-talk dictation for Mac. Hold the hotkey (default **⌥ Option + `** ), speak, release — the
text is copied to the clipboard and, if Accessibility access is granted, typed into whatever app
has focus. Fully on-device (WhisperKit, large-v3-turbo). Built per [the pipeline spec](../specs/2026-07-01-mac-voice-dictation-v1.html).

## Build

```
./Scripts/build-app.sh
cp -R .build/release/VoiceDictation.app /Applications/
```

Produces `.build/release/VoiceDictation.app`, ad-hoc signed. Installed copy lives at
`/Applications/VoiceDictation.app` — after any rebuild, re-copy it there (`rm -rf` the old one
first) and relaunch; remember you'll need to re-grant mic/Accessibility per the note below.

**Launch at login:** not wired up yet. Two ways to add it, in increasing order of effort — manual
(System Settings → General → Login Items → `+` → pick `/Applications/VoiceDictation.app`, no code
change) or self-registering (`SMAppService.mainApp.register()`, a few lines, prompts the user once
on first launch). Ask if you want either added.

No Xcode is installed in this environment — only Command Line Tools — so the app is built with
plain `swift build` and hand-assembled into a `.app` bundle rather than via `xcodebuild`. Two
things this forced:

- **KeyboardShortcuts is pinned to `1.15.0`** (see `Package.swift`). Versions ≥1.16.0 use SwiftUI's
  `#Preview`/`@Entry` macros, whose macro-plugin binaries only ship inside Xcode.app and fail to
  resolve under Command Line Tools alone. If Xcode ever gets installed, this pin can be lifted.
- **`swift test` doesn't run** — Swift Testing's runtime discovery is wired for Xcode's toolchain
  and fails to locate its own dylib even after fixing every rpath. `Cleanup.swift`'s logic (the
  only pure-logic piece) was verified with a standalone script instead; `Tests/` is left in place
  and should work once Xcode is installed.

## First run — permissions checklist

The app is menu-bar only (no Dock icon, no window). On first hotkey press:

1. **Microphone** — macOS prompts automatically (`NSMicrophoneUsageDescription` is set). Allow it.
   The first press only triggers this prompt (permission is granted asynchronously, after the key's
   already been released) — press the hotkey again once you've allowed it to actually record.
2. **Accessibility** (optional, for typed insertion) — open the menu bar icon → Settings…, and click
   "Grant Accessibility Access…". Without it, transcribed text still goes to the clipboard, it's
   just not auto-typed into the focused app.

**Re-granting after rebuilds:** the app is ad-hoc signed (`codesign --sign -`), not signed with a
real certificate. TCC keys permission grants off the build's content hash, which changes on every
rebuild — so expect to re-grant microphone and Accessibility access each time `build-app.sh` runs.
This is fine for occasional local rebuilds; if it becomes annoying, sign with a self-signed
code-signing certificate instead (Keychain Access → Certificate Assistant → Create a Certificate →
Code Signing) and swap `--sign -` for `--sign "<cert name>"` in `Scripts/build-app.sh` — a real
identity's grants survive rebuilds.

## Smoke test

Nothing below could be verified headlessly — no Xcode, no interactive desktop session in this
environment. Run through this after installing:

- [ ] App icon appears in the menu bar (mic symbol) with no Dock icon.
- [ ] Hold the hotkey (⌥ + \` by default) → macOS asks for microphone access → allow it. (This first
      press only triggers the prompt — nothing records yet.)
- [ ] Hold the hotkey again, say a sentence, release → menu bar icon shows "Transcribing…" briefly,
      then back to idle.
- [ ] Paste (⌘V) into any app — the transcribed text is there.
- [ ] Open Settings from the menu, click "Grant Accessibility Access…", grant it in System Settings.
- [ ] Hold the hotkey again, speak, release → text is typed directly into the focused app (not just
      clipboard).
- [ ] Change the hotkey in Settings → confirm the new combo works and the old one no longer does.
- [ ] Say something with a filler word ("um", "uh", "like") → confirm it's stripped from the output.

## Known gaps for a future pass

- First hotkey press after launch is slower than subsequent ones — the WhisperKit model downloads
  (~1.5GB) and loads on first use if not cached; `Transcriber.preload()` kicks this off at launch
  to hide most of it, but a cold start with no model cached will still take a while.
- No visual/audio feedback while recording beyond the menu bar icon — worth a system sound or HUD
  if held-and-forgot becomes an issue in practice.

## Troubleshooting

**"Transcription failed: Tokenizer configuration is missing."** — WhisperKit downloads the model
weights and the tokenizer from two different HuggingFace repos into a shared cache at
`~/Documents/huggingface/models/`. If two instances of the app run at the same time (e.g. you
testing one copy while another is still open from an earlier launch), both write to that same
folder and the download can land corrupted — usually missing `tokenizer_config.json` while
`tokenizer.json` and `config.json` are present. Fix: quit every running instance
(`pkill -f VoiceDictation`), delete the affected model folder under
`~/Documents/huggingface/models/openai/`, and relaunch with exactly one instance running. The
CoreML model weights (the large, slow-to-download part) are unaffected and won't need to
re-download.

**Menu bar icon not visible** — modern macOS hides new status items behind a `>>` chevron at the
right edge of the menu bar when it's crowded, sometimes without showing the chevron at all if
there's truly no room. If nothing appears, quit a couple of other menu bar apps to free space and
relaunch.

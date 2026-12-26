<picture>
  <source media="(prefers-color-scheme: dark)" srcset="app/assets/brand/logo_dark.png">
  <img src="app/assets/brand/logo_light.png" alt="Audiobook Companion" width="420">
</picture>

# Audiobook Companion — for Audiobookshelf

**See the story you're hearing.**

Audiobook Companion is a Flutter app for [Audiobookshelf](https://www.audiobookshelf.org/),
the self-hosted audiobook server. It is two things at once:

1. **A capable audiobook player** — sign in with your ABS account, browse your
   library, and listen with full playback controls, chapter navigation, and a
   sleep timer.
2. **An illustrated companion** — books are transcribed with whisper.cpp and
   enriched with **Google Gemini** (your own API key): a cast of characters,
   places, chapter summaries, and illustrations styled after the book's own
   cover art.

The app connects to a **self-hosted Companion server** (Go, `server/`) that sits
in front of Audiobookshelf. It passes sign-in, library and audio through to ABS,
transcribes with whisper.cpp (GPU sidecar) or Gemini, calls Gemini with the
server's key, and the app syncs the results. It is the only address the app
needs, so while it is down the app can't sign in, browse or download.

No Companion server? Connect the app straight to Audiobookshelf and books are
processed on the phone itself.

| Folder | What |
|---|---|
| `app/` | The Flutter app (iOS + Android) |
| `server/` | The Go server — see [server/README.md](server/README.md) |
| `third_party/` | whisper.cpp + Vulkan-Headers (Android build, server whisper-server) |
| `docs/`, `prototypes/` | PRD and the HTML design prototypes |
| `licenses/` | Licenses of the bundled fonts and whisper.cpp builds |

The core mechanic is **"sealed until heard"**: everything the companion
produces is spoiler-gated to your furthest listening position. Characters you
haven't met are dashed cards reading *"Meet in Ch. 12"*; chapters you haven't
reached stay sealed; bios are versioned per chapter so even an unlocked
character's description never reveals what you haven't heard. Content unlocks
in real time as you listen, with toasts (✦ *New character: Wren Halloway*).

> **Status:** library, playback and the companion pipeline are real. Books
> stream from your server or play from a download without a connection, with
> lock-screen and headset controls. Your place is saved on the device first
> and synced with Audiobookshelf when it can be reached; across devices, the
> most recent listening wins.
> See [docs/PRD.md](docs/PRD.md) for the product spec and roadmap, and
> [CLAUDE.md](CLAUDE.md) for the engineering guide.

## Screens

| | |
|---|---|
| **Connect** | Companion (or ABS) server URL + ABS credentials — real login, insecure-http opt-in |
| **Onboarding** | Art style; plus speech model and Gemini key when connected straight to ABS |
| **Library** | Covers, series grouping, search/filters, per-book pipeline badges, Continue hero |
| **Book detail** | Waveform spoiler scrubber + Characters / Chapters / Places tabs with sealed cards |
| **Character** | Portrait, chapter-versioned bio, "appears in" chips, lazy alternate looks |
| **Chapter** | Chapter art, spoiler-safe summary, cast, transcript excerpt, *Listen from here* |
| **Player** | Live tap-to-seek transcript, IN SCENE cast, fullscreen art, sleep timer, chapter prev/next |
| **Queue** | The processing pipeline: download → transcribe → find entities → draw chapters → draw portraits |
| **Settings** | Spoiler toggle, Gemini key, speech model, art style, skip amount, theme + 6 accents, storage |

Phone gets a 3-tab bar + mini-player; tablet (≥900 px) gets a persistent
sidebar + docked player bar.

## Architecture (short version)

- **Flutter** (iOS + Android phone/tablet for v1), **Riverpod** with code
  generation, feature-first folders, repository pattern, **freezed** models,
  **go_router** with a stateful shell.
- A custom neo-brutalist design system (`ThemeExtension<NeoTokens>`): paper/ink
  tokens, hard offset shadows, Fredoka / Geist / IBM Plex Mono, halftone
  placeholders, light/dark/system + 6 accent swatches.
- **The spoiler invariant** `unlocked(t) = t ≤ furthest_position` is enforced in
  the repository layer with sealed types — widgets cannot receive sealed data.
- **The playhead is the scheduler**: the pipeline works ahead of your listening
  position, and cheap text jobs finish before paid art.

Full detail: [CLAUDE.md](CLAUDE.md) · [docs/PRD.md](docs/PRD.md) ·
design source in [prototypes/](prototypes/).

## Getting started

**The server** ships as a Docker image. You need an Audiobookshelf server, an API
key from it, and a Gemini API key. [server/README.md](server/README.md) has the
settings and a Compose file with everything in place.

**The app** isn't in the stores yet, so build it yourself. Requirements: Flutter
≥ 3.47 / Dart ≥ 3.13, and Xcode (iOS) or an Android toolchain; Go ≥ 1.27 to work
on the server. All `make` targets run from the repo root.

```bash
git clone --recurse-submodules https://github.com/m18h/audiobook-companion.git
cd audiobook-companion
make setup       # pub get + code generation (app/)
make run         # run on the default device
make server-run  # run the Go server (COMPANION_* env; see server/README.md)
make sample-book # a public-domain audiobook to test with
```

On the app's connect screen, enter the Companion server's address (default port
8484) and your Audiobookshelf username and password. To switch servers, sign out
in Settings and connect again.

Mock-phase conveniences (compile-time flags):

```bash
make run-signed-in                  # skip connect/onboarding with seeded settings
make run-signed-in START=/player    # ...and jump straight to any route
```

Useful routes for `START`: `/library`, `/queue`, `/settings`, `/player`,
`/library/book/bk-salt-cartographer`.

## Development

```bash
make gen        # build_runner (after touching @riverpod / @freezed files)
make watch      # build_runner in watch mode
make check      # analyze + test the app (CI runs this too)
make check-all  # ...plus go vet + go test for the server
make sim        # signing-free iOS compile check
make help       # everything else
```

Tests to know about: `app/test/spoiler_gate_test.dart` covers the one invariant
that must never break.

### GPU transcription (native bits)

Whisper runs GPU-accelerated where the hardware allows it:

- **iOS — Metal**: vendored `app/ios/WhisperMetal` pod (whisper.cpp v1.9.2
  xcframework behind a tiny `wm_*` C shim).
- **Android — Vulkan**: vendored `app/android/app/src/main/jniLibs/arm64-v8a/
  libcompanion_whisper.so` — whisper.cpp v1.9.2 with the CPU + Vulkan backends
  statically linked behind the same shim. Rebuild with `make android-whisper`
  (needs `brew install shaderc spirv-headers`, the Android NDK r28+, and
  `third_party/{whisper.cpp,Vulkan-Headers}` checkouts — see
  `app/tool/android_whisper/build.sh`).

Android GPU is **probe-gated per device**: Adreno drivers can abort the whole
process on a bad pipeline compile, so the first transcription runs inside a
persisted probe window — if the app dies mid-probe (or no Vulkan device
exists), the device is permanently routed to the CPU engine instead.

## Roadmap

1. ~~Design system, adaptive shell, all screens on mock data~~ ✅
2. ~~Real ABS client (login, library, covers) + real audio (just_audio / audio_service)~~ ✅
3. ~~Downloads, whisper.cpp transcription, Drift persistence, real job scheduler~~ ✅
4. ~~Gemini entity extraction with the rolling registry + spoiler-safe versioned bios~~ ✅
5. ~~Image generation (cover as style reference)~~ ✅, quota ledger
6. Pipeline hardening, App Store and Google Play release

Later: PocketBase backend (subscriptions/payments tracking only), web.

## License

Copyright © 2026 Michael K. Essandoh. All rights reserved for now: the code is
public to read, but no license to use or redistribute it has been granted yet.
Bundled third-party work keeps its own license, see [licenses/](licenses/).

Not affiliated with Audiobookshelf.

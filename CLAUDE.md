# CLAUDE.md — Audiobook Companion

## What this is

**Audiobook Companion** (store ID `dev.essandoh.audiobookcompanion`, published by
Essandoh.DEV; called Diorama until Dec 2026, a name the prototypes still use; the name
on the phone itself, under the icon and in system prompts, is the short "AB Companion"): a
Flutter companion app (iOS/Android, phone + tablet) for a self-hosted
Audiobookshelf server, plus a **self-hosted Go server** that sits in front of ABS. It
streams/plays audiobooks, transcribes them with **whisper.cpp**, and uses **Gemini** to
generate spoiler-gated Characters, Places, and illustrated Chapters — image generation takes
the book's **cover art as a style reference**.

Repo layout: `app/` (Flutter), `server/` (Go — the processing pipeline),
`third_party/` (whisper.cpp + Vulkan-Headers, shared by the Android build and the
server's whisper-server), `docs/`, `prototypes/`. Public at `github.com/m18h/audiobook-companion`: personal
hosts, device IDs and keys go in the gitignored files only (`local.mk`,
`server/compose.yaml`, `server/kanea.hcl`, `server/secrets/`). CI
(`.github/workflows/ci.yml`) publishes `ghcr.io/m18h/audiobook-companion-server`
from `main` and `v*` tags.

**One server URL, two modes** (`AppSettings.serverUrl` + `viaCompanion`, detected from
`GET /healthz` at connect):

- **Companion server (the normal setup):** the app talks ONLY to it. Login, token
  refresh, library, covers and audio are proxied to ABS; books process there
  (whisper-server sidecar or Gemini, with the server's own key) and the app mirrors
  results. When it is down there is no login, library or download, and **no
  on-device fallback** (the audio comes through it too): Process reports it
  unreachable.
- **Straight to ABS (no Companion server):** the on-device pipeline below runs.

Per book, `companion_books.processor` (`local`|`server`) says where it ran.

Two load-bearing ideas govern everything:

1. **The spoiler invariant:** `unlocked(t) = !spoilerProtection || t ≤ furthest_position_ms`.
   Chapter summaries, entity descriptions and ALL art (portraits and places too) are made from
   a whole chapter, so their `t` is that chapter's END (`revealedChapterIdx`); only name and
   role unlock at first-heard.
   Companion content beyond the listener's furthest position is *sealed* — enforced in the
   repository layer, never in widgets.
2. **The playhead is the scheduler:** processing is a per-chapter job DAG that stays ~2 chapters
   ahead of the furthest-listened position; everything beyond that is cold work gated on
   charging + Wi-Fi. On iOS, processing runs during playback (background audio keeps the
   process alive) or in the foreground — never promise overnight background processing.

**Product truth lives in `docs/PRD.md`.** Design source: the two HTML prototypes in `prototypes/`
(don't modify them). The Go server is **self-hosted by the user** (their hardware,
their Gemini key) — not our infrastructure. PocketBase is still a later phase scoped to
**subscriptions/payments tracking only**.

## Companion server (`server/`)

Go (module `companion/server`), stdlib `net/http`, pure-Go SQLite (`modernc.org/sqlite`,
`CGO_ENABLED=0`), hand-rolled Gemini REST client. Contract: `server/API.md` — the app
side is `app/lib/core/companion/companion_api.dart`; change both together.

- **ABS proxy** (`internal/api/proxy.go`): `/login`, `/logout`, `/auth/*`, `/status`
  and `/api/*` go to ABS verbatim with the caller's credentials, never the server's
  API key. Own routes live under `/companion/`; NEVER add one under `/api/`, that
  namespace is ABS's.
- **Auth:** ABS owns accounts and tokens. For `/companion/*` the server validates the ABS
  access token against ABS `/api/me` (sha256-keyed short cache) and checks item access
  with the user's token. It answers **401 only when ABS rejected the token** and 502
  when ABS is unreachable. The app's `AbsAuthInterceptor` (one instance, on `absDio`,
  shared by both API clients so refreshes stay single-flight) signs out only when the
  refresh itself is rejected (401/403), never on an outage. Background work uses the
  server's own ABS API key.
- **Pipeline:** a port of the on-device DAG (download → transcribe → extract → images),
  same priorities/retries/settle rules. Transcription posts 16 kHz WAV chunks to a
  whisper.cpp `whisper-server` sidecar (`COMPANION_WHISPER_URL`; model loaded once, GPU via
  the image's cuda/vulkan tags) or Gemini (`COMPANION_TRANSCRIBER=gemini`).
- **Sync:** every companion row carries a global `rev`; each book has an `epoch` that
  changes on wipe. `GET /companion/books/{id}/companion?epoch&since` returns deltas (or a full
  set on epoch mismatch). Content is book-level and **not spoiler-gated on the wire** —
  the gate stays in the app's repository layer, same as for on-device data.
- **App mirror:** `ServerSync` (`features/pipeline/application/server_sync.dart`) polls
  `/companion/status` (4s while server work is in flight, 2 min idle, stopped in background),
  replaces mirrored jobs wholesale, pulls deltas into Drift, and fires the same
  ready/failed notifications. Server art rows have an empty `filePath`; `CompanionArt`
  streams them by id (`CachedNetworkImage` + ABS bearer). Local-loop queries exclude
  `processor = server` books.

## Current status: real ABS data + persistence

**Real:** ABS login (`core/abs/` — access/refresh JWTs, refresh-on-401
single-flight, `POST /api/authorize` boot validation), library browse with
authenticated covers, chapter metadata, server progress read (merged
monotonically into furthest), persistent settings (`shared_preferences` via
`SettingsRepository`) and tokens (`SecureStore` → Keychain/
EncryptedSharedPreferences; password never stored), per-book progress
persisted locally. Plain-http servers require an explicit in-app opt-in
(Android `network_security_config.xml` + iOS ATS exception exist for this).

**Real pipeline (this phase):** Drift DB (`core/db/app_database.dart` —
companion_books, book_chapters, transcript_segments, entities(+versions),
jobs), a sequential job scheduler (`features/pipeline/application/
pipeline_service.dart`: download → transcribe → extract per chapter,
retry w/ backoff, orphan-reset on boot, pause/resume), on-device whisper via
`whisper_ggml` (`TranscriptionEngine` seam), Gemini entity extraction
(`features/ai/extraction_service.dart`: rolling registry, conservative merge,
quote→timestamp anchoring — model NEVER sees text beyond the chapter), real
Gemini key management (secure storage, validate-on-save; extraction jobs park
in `waitingKey` until a key exists). `ProcessingBoost` MethodChannel keeps
the device awake/unthrottled while jobs run (foreground sessions; platform
services later). Gemini model names live in ONE file per side (`gemini_api.dart`,
`server/internal/gemini/client.go`): the lite tier transcribes, extraction uses a
stronger model (`kGeminiExtractModel` / `ExtractModel`) because it must recognise
returning characters under misheard names. In a `responseSchema`, list every field
under `required`: the model silently omits optional ones. An entity's `role` is shown
ungated once it is met, so it is written once and never updated by later chapters.
Names found so far (+ title, author) go to the transcriber as spelling hints
(`TranscriptionHints` / `transcribe.Hints`; on-device whisper can't take them).

**Chapters:** ABS's chapters are used whenever it has them, each with the audio
pieces it covers (`{ino, atMs, startMs, endMs}`: M4B chapters share a file, a
chapter can span files) and cut out by ffmpeg `-ss/-t`; only without ABS
chapters is each file one chapter. Never fold chapters together: descriptions
and summaries unlock per chapter, so a too-big chapter leaks spoilers. The rules
live twice, keep them equal: `planChapters`
(`features/pipeline/domain/chapter_plan.dart`) and `ChaptersFromItem`
(`server/internal/pipeline/chapters.go`). A chapter up to 5 minutes may have no
speech (credits): no transcript, no summary, no art.

**GPU transcription:** iOS uses Metal via the vendored
`ios/WhisperMetal` pod (whisper.cpp v1.9.2 xcframework, `wm_*` C shim,
flash_attn on). Android uses Vulkan via vendored
`jniLibs/arm64-v8a/libcompanion_whisper.so` (whisper.cpp v1.9.2 + CPU+Vulkan
backends statically linked behind the same `wm_*` shim —
`tool/android_whisper/`, rebuilt with `make android-whisper`). Adreno
drivers can hard-abort (uncatchable), so `WhisperVulkanEngine` probe-gates
GPU per device: a `whisperGpu.probing2` pref is set, a ~12s clip is
transcribed on GPU, then the pref clears; if the app dies inside that short
window, next launch blacklists GPU (`whisperGpu.verdict2=cpu`) and routes
to `WhisperGgmlEngine` (separate .so, never touches Vulkan). No GPU device
found also settles `cpu`. (Keys are `*2` — v1 probed with a whole chapter,
so any force-kill during it falsely blacklisted the device.) flash_attn
stays OFF on Android (garbage + 10x slower on Adreno). OpenCL deliberately
not built: ggml's Adreno OpenCL backend excludes A6x phone/tablet drivers
(Tab S7+ = Adreno 650) and trips encoder asserts even on supported parts.

**Cloud transcription (opt-in):** `GeminiTranscriptionEngine` — chapters
whose device settled `cpu` can transcribe via the user's own Gemini key
(~\$0.06/audiobook-hour): ffmpeg splits the chapter into 10-min 32kbps AAC
clips, each goes inline to `kGeminiModel` with a timestamped-JSON
responseSchema, clip times are offset onto the chapter timeline
(`segmentsFromClipJson`). `RoutedTranscriptionEngine` picks cloud vs local
PER CALL: `cloudTranscription` setting AND `geminiKeySet` AND GPU verdict
`cpu`. Sends AUDIO to Google — strictly opt-in (Settings toggle states it).
Queue chip shows `Cloud · Gemini` when active.

**Background processing (Android) + notifications:** `PipelineNotifications`
(`core/platform/`) drives a HAND-ROLLED keepalive service
(`android/.../ProcessingService.kt` via the `companion/processing_service`
MethodChannel — flutter_foreground_task 11's null-callback service
self-stopped after ~14s in testing, so it was dropped): startForeground +
partial wakelock only; the pipeline stays in the MAIN isolate. Event
notifications use flutter_local_notifications. The pump loop starts/stops
the service; `_activity` lines mirror onto its LOW-importance notification
(percent ticks stripped). Book settle (`_maybeFinishBook`, also reached
from `_failOrRetry`'s terminal branch) fires ready/failed notifications on
`companion_events` (HIGH), deduped by the `shouldNotifySettle`
status-transition check. Permission prompt fires once, on the first
Process tap. Android 15: dataSync|mediaProcessing = two 6h/24h budgets,
reset whenever the app foregrounds; `onTimeout` stops the service cleanly.
Samsung App Sleep can still bucket the app after ~3 days of disuse
(`requestIgnoreBatteryOptimization()` exists if ever needed). iOS: no FGS
equivalent — notifications work, keepalive is ~30s grace then suspension
(background audio will cover this once playback lands).

**Image generation (real):** `features/ai/image_generation_service.dart` —
a `generateImages` job per chapter (runs after `extractEntities`, last in
`typePriority` so cheap text finishes before paid art). Per chapter: the
chapter's key-scene art + up to `kMaxSubjectImagesPerChapter` (4) subject
images, earliest-heard first — extraction is generous and every image is
billed. Prompts are versioned (`image_prompts.dart`, `kImagePromptVersion`)
and ALWAYS logged; `--dart-define=IMAGE_DRY_RUN=true` logs without
spending. Cover(s) ride along as style references
(`computeStyleReferenceCovers` — a plain function, NOT the autoDispose
provider: awaiting that from the keepAlive service disposes it mid-flight).
Assets land in `image_assets` (schema v3) + `<docs>/books/<id>/images/`;
`wipeBook` clears rows, `deleteBookImages` the files. UI: `CompanionArt`
falls back to `HalftonePanel` until a file exists.

Model minefield — the PRD's `gemini-2.5-flash-image` is deprecated, every
`-preview` id shut down 2026-06-25, and `gemini-3.1-flash-image` was
deprecated 2026-10-06. Current: `kGeminiImageModel =
'gemini-nano-banana-2.1'` (~$0.034/image at 1K), no fallback chain on
purpose. `gemini-3-pro-image` is the only model formally documenting style
references (max 3) at ~4x the price — switch the const if quality
disappoints. Response parsing MUST skip `thought: true` parts (reasoning
models emit interim draft images) and read `inlineData.mimeType`.
**Image models have NO free tier** — a key without billing returns 429
`limit: 0`, mapped to `isBilling`. Safety/recitation refusals and billing
failures are `isTerminal`: failed once, never retried (auto-rewriting to
dodge a filter risks the user's own account under Google's PUP).

**Playback (real):** `PlaybackEngine` (`features/player/domain/`) plays a book's
files as one timeline: `JustAudioEngine` (just_audio + an audio_service handler,
created in `main()`), or the silent `SimulatedEngine` for the mock dataset.
`PlayerController` owns the rules: sleep timer, unlocks, recording what was heard,
and reloading a broken stream at the same place (ABS access tokens last an hour, so
a long listen always hits one 401). Lock-screen art is the book cover, never chapter
art, and headset next/previous skip seconds: a chapter jump would unseal content.
The engine's own pause (phone call) must not be answered with `engine.pause()`, or
it won't resume.

**Listening sync (offline-first):** `PlaySync` writes each sitting to
`listening_sessions` and pushes it with `POST /api/session/local-all`; "finished" /
"unread" taps wait in `progress_marks`. Most recent listening wins on both sides,
`furthest` only advances. Checked against ABS 3.0; keep these: push sessions NEWEST
FIRST (ABS stamps a book's first progress with its own clock and then rejects
anything older), send a mark twice on a book without progress (same reason), and
`/api/authorize` returns no token. Progress is stored per ABS user. Never test this
against a real account: it moves the listener's place.

**Downloads:** `DownloadController`, one book at a time, only when asked, resumed
with Range requests from `.part` files; `book_media` keeps files and chapters so a
downloaded book needs no server. Uses our dio, not `background_downloader`, which
writes request headers (the access token) to plain storage. On iOS a download
therefore pauses while the app is suspended.

**Riverpod pauses a provider's `ref.listen`s while no widget watches it**: services
that must keep hearing something are watched in `app.dart`.

**iOS simulator builds don't work on Apple Silicon with Xcode 27**
(`ffmpeg_kit_flutter_new_min` has no arm64 simulator slice): use a device, or
`flutter build ios --debug --no-codesign` as the compile check.

E2E testing: `make emu` (clipboard sharing for pasting the Gemini key),
disposable ABS in Docker + `make sample-book` (a LibriVox book).

Dev conveniences (compile-time):
- `--dart-define=MOCK_SIGNED_IN=true` — Salt Cartographer demo dataset, no server
- `--dart-define=MOCK_START=/player` — initial route override (any route path)

For end-to-end testing without a real server: a disposable ABS works well —
`docker run --rm -p 13378:80 -v …:/config -v …:/metadata -v …:/audiobooks
ghcr.io/advplyr/audiobookshelf`, `POST /init` to create the root user, then
connect from the Android emulator via `http://10.0.2.2:13378`.

Note: `riverpod_lint`/`custom_lint` are temporarily removed — custom_lint pins
analyzer ^8, which conflicts with freezed 4 / riverpod_generator 4. Re-add when
custom_lint supports analyzer 14.

## Commands

```bash
cd app
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # riverpod/freezed/drift codegen
flutter analyze
flutter test
flutter run -d <device>                                    # iOS sim / Android emulator
flutter build ios --debug --no-codesign                    # signing-free compile check

cd server
go build ./... && go vet ./... && go test ./...
```

Codegen is required after touching any `@riverpod`, `@freezed`, or Drift table file.
Drift schema bumps need a migration test (`app/test/server_mirror_test.dart` has the
v3→v5 and v5→v6 ones).

The root `Makefile` mirrors these (`make setup/gen/check/run/run-signed-in/sim`, and
`make server-build/server-test/server-vet/server-run/server-whisper`; `make check-all`
runs both); `make help` lists everything.

## Architecture map

App (`app/`): feature-first + thin core. Each feature has `domain/` (freezed models, abstract
repositories, providers), `data/` (impls: ABS API, Drift, Gemini), `presentation/` (screens +
controllers).

```
app/lib/
  core/
    abs/             # ABS REST client + auth interceptor (shared with the Companion client)
    companion/       # Companion server REST client (contract: server/API.md)
    design_system/   # NeoTokens ThemeExtension, NeoCard/NeoButton/NeoChip/NeoProgress, typography
    network/         # dio builders, TLS policy, auth + log-redaction interceptors
    db/              # Drift database, DAOs, migrations
    storage/         # flutter_secure_storage wrapper, file-layout service
    platform/        # foreground service (Android), BGTask (iOS), thermal/battery/connectivity gates
    utils/           # Result<T, AppFailure>, secret-scrubbing logger
  features/
    connect/ onboarding/ library/ book_detail/ player/
    pipeline/        # job scheduler, lanes, queue screen
    transcription/   # whisper isolate, model download manager
    ai/              # Gemini REST client, versioned prompt templates, rolling entity registry
    entities/        # character/place pages, versioned descriptions
    settings/
```

**Pipeline in ten lines:** every unit of work is an idempotent job row in Drift keyed
`(book_id, chapter_idx, job_type)`: download file → ffmpeg-extract chapter WAV (16 kHz mono) →
transcribe (whisper isolate, ~10-min checkpointed chunks) → one Gemini call for entities + summary
(rolling registry in, registry delta out, descriptions versioned per chapter) → lazy images
(chapter art in hot window; portraits near first-heard; alt looks cold). A single scheduler loop
reprioritizes on playhead movement; concurrency lanes: 1 whisper isolate (model stays loaded),
1 download, 1 Gemini text + 1 image behind token buckets + a persisted
daily quota ledger, 1 ffmpeg. States: `pending → ready → running → done | failed | paused`;
orphaned `running` jobs reset to `ready` on launch. All long work must be resumable from the DB
after a force-kill.

## Key packages (and why — don't swap without reading this)

| Concern | Package | Why / why not the alternative |
|---|---|---|
| Playback | `just_audio` + `audio_service` + `audio_session` | Full audio_service (not just_audio_background): custom actions (skip ±N, chapter nav) + coexistence with the processing notification |
|Downloads|own dio client (`downloadResumable`)|NOT `background_downloader`: it persists request headers, i.e. the ABS token, outside secure storage|
| Whisper | `whisper_ggml` | Maintained, MIT, bundles recent whisper.cpp + VAD. NOT `whisper_flutter_new` (stale, GPL-3.0). Escape hatch: vendor our own FFI binding behind `TranscriptionEngine` |
| ffmpeg | `ffmpeg_kit_flutter_new` | Maintained fork; original FFmpegKit retired 2025. Align its version with whisper_ggml's ffmpeg dep (duplicate native libs) |
| DB | `drift` + `drift_flutter` | Reactive stream queries drive queue/unlock UI; isolate-safe (whisper isolate writes, UI reads). NOT Isar (abandoned) |
| HTTP | `dio`, hand-rolled ABS + Gemini REST clients | NOT deprecated `google_generative_ai`; NOT `firebase_ai` (assumes Firebase creds — conflicts with BYO key). The thin REST client IS the PocketBase seam |
| State | `riverpod` + `riverpod_annotation` + generator | Mandated |
| Routing | `go_router` (`StatefulShellRoute.indexedStack`) | 3-tab phone shell ↔ sidebar tablet shell via breakpoint |
| Models | `freezed` + `json_serializable` | |
| Secrets | `flutter_secure_storage` | Keychain `whenUnlockedThisDeviceOnly`; Android EncryptedSharedPreferences |
| Covers | `cached_network_image` | Generated art is local-file; no cache layer |
| Background | Hand-rolled `ProcessingService.kt` (dataSync\|mediaProcessing) + `flutter_local_notifications` | flutter_foreground_task 11's null-callback keepalive self-stopped in testing — ~100 lines of Kotlin we control beat a plugin we fight. iOS: BGProcessingTask channel later |
| Fonts | Bundle Fredoka / Geist / IBM Plex Mono as assets | Offline app — no runtime google_fonts fetching |

Pin native-dependency versions (`whisper_ggml`, `ffmpeg_kit_flutter_new`) — both are
small-maintainer forks in an ecosystem graveyard.

## Conventions

- **Riverpod:** codegen only (`@riverpod`); controllers are `AsyncNotifier`s; no `ref.read` inside
  `build`; presentation imports providers, never repository implementations; repositories are
  constructed/owned by providers.
- **Errors:** `Result<T, AppFailure>` at every repository boundary; raw exceptions never cross
  layers; job failures are typed enums with user-facing reasons (bad key, quota, safety block,
  network, storage).
- **Models:** freezed for all domain models; Drift row ↔ domain mapping lives in `data/`.
- **Reactive UI:** Drift stream queries → providers → UI (queue progress, unlock badges, storage
  stats). No polling.
- **Naming:** `*_repository.dart` (abstract, in domain) / `*_repository_impl.dart` (data),
  `*_controller.dart` (presentation), snake_case files, feature-local widgets stay in the feature.
- **Theming:** feature code consumes `NeoTokens` (ThemeExtension) only — never raw colors or
  hard-coded shadows. Hard offset shadows are `BoxShadow(blurRadius: 0, offset: Offset(2,2))`.
- **IDs & sync seams:** client-generated UUIDs; every table has `updated_at`; all user-content
  writes go through repositories (a sync engine must be able to observe them later).
- **Prompts:** Gemini prompt templates are versioned assets; `prompt_version` is part of every
  asset cache key. Changing a prompt means bumping its version, never editing in place.

## Security rules (OWASP MASVS-mapped — non-negotiable)

- Secrets (ABS token, Gemini key) live **only** in `flutter_secure_storage`. Never in Drift,
  SharedPreferences, logs, or crash reports. (MASVS-STORAGE-1) Server side: the Gemini
  key and ABS API key come from env / `*_FILE` secrets only; user ABS tokens are never
  persisted or logged (cache keys are sha256 hashes).
- The logger scrubs tokens, API keys, and URLs with credentials; use it everywhere — no raw
  `print`. (MASVS-STORAGE-3)
- TLS enforced by default; certificate validation is never disabled; plain-HTTP server
  connections only via the explicit, frictioned LAN opt-in, surfaced in Settings. The
  Companion server relays ABS passwords and tokens: it never stores or logs request
  bodies, headers or query strings. (MASVS-NETWORK-1)
- Validate the server URL (scheme allowlist, no embedded credentials) and **schema-validate every
  Gemini JSON response before persisting**. (MASVS-CODE-4)
- Transcripts and generated art never leave the user's own infrastructure (device or their
  self-hosted Companion server) except transcript text/audio sent to their own Gemini key.
  No analytics/telemetry in v1.

## Pipeline invariants

- Jobs are idempotent and content-hash cached — text: `(transcript_hash, registry_hash,
  prompt_version, model)`; images: `(prompt_hash, art_style, refs_hash, model)` where refs_hash
  covers the WHOLE style-reference set — own cover plus series-sibling covers
  (`styleReferenceCovers` in `features/ai/style_reference.dart`, built and waiting
  for image generation; nearest series numbers first, capped at 4). A job whose key
  already has an asset is a no-op.
- **Never surface entity data beyond the furthest position** — the spoiler gate is an app
  repository concern (server data is mirrored ungated into Drift and gated on read, exactly
  like on-device data); Gemini calls structurally never receive transcript text beyond the
  chapter being processed — on the server as on the device.
- Timestamps are never model-generated: locate the model's verbatim quote in transcript segments,
  else the first time the name is spoken, else the chapter's END (too late is safe, too early spoils).
- whisper runs only in its dedicated isolate; the model loads once and stays loaded.
- Entity merges are conservative: auto-merge only on model-returned `registry_id`; otherwise new
  entity + `possible_alias_of`.
- Track **furthest** position, not just current; `furthest = max(local, ABS server)` — monotonic.
- Check battery/thermal/connectivity gates before heavy work; cold jobs require charging by default.
- Rate-limit Gemini through the lane token buckets + daily ledger — no direct calls from features.

## Testing

- **Pure-Dart unit tests** (the valuable core): registry merge logic, quota ledger, priority
  scheduler, spoiler gating, quote→timestamp anchoring.
- **Drift:** in-memory DB tests for DAOs; migration tests for every schema bump.
- **Goldens:** NeoTokens widgets, light + dark, sealed/unlocked card states.
- **Feature tests:** fake `AbsApi` / `AiProvider` / `TranscriptionEngine` implementations — never
  hit real services in tests.
- **Torture tests (Phase 5):** kill the app mid-download / mid-transcription / mid-generation and
  assert clean resume.

## Do / Don't

- **Don't** add Firebase, Isar, `google_generative_ai`, `whisper_flutter_new`, or the retired
  `ffmpeg_kit_flutter`.
- **Don't** call Gemini outside the rate-limited lanes, log secrets, or disable TLS checks.
- **Don't** put spoiler-gating logic in widgets, or show sealed data in any debug UI shipped to
  users.
- **Don't** edit files in `prototypes/` — they're the design reference.
- **Do** keep PocketBase seams abstract (`AiProvider`, `EntitlementService` with `AlwaysEntitled`,
  abstract repositories), version prompts, pin native deps, and profile on mid-range Android —
  it's the honest performance baseline.

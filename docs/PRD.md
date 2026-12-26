# Audiobook Companion — Product Requirements Document

**Status:** v1 draft · October 2026
**Platforms (v1):** iOS + Android, phone and tablet. Web and desktop deferred.
**Design source:** `prototypes/Audiobook Companion - Mobile.html` and `prototypes/Audiobook Companion - Web.html` (fully interactive HTML prototypes; the web file carries the tablet/desktop layout).

---

## 1. Overview & positioning

Audiobook Companion is a Flutter app for [Audiobookshelf](https://www.audiobookshelf.org/) (ABS), the self-hosted audiobook server. It is two things at once:

1. **A capable audiobook player** — connect to your ABS server, browse your library, stream or download books, with full playback controls, lock-screen integration, and progress sync back to the server.
2. **An illustrated companion** — the app transcribes each book **on-device** (whisper.cpp), then uses **Google Gemini** (the user's own API key) to discover the book's **Characters** and **Places**, summarize **Chapters**, and generate illustrations — one key-scene image per chapter, character portraits, and place art — all styled after the book's **cover art**, which is passed to the image model as a visual style reference.

**The product thesis: "sealed until heard."** Everything the companion produces is spoiler-gated. A character you haven't met yet is a dashed card reading "Meet in Ch. 12." A chapter you haven't reached is sealed. As you listen, content unlocks in real time with toasts ("✦ New character: Wren Halloway"). Descriptions are *versioned by chapter*, so even an unlocked character's bio never reveals anything beyond where you've listened.

**v1 is self-hosted and free.** The app connects to the user's own **Companion server**, which sits in front of ABS: it proxies sign-in, library and audio, runs transcription and generation with the user's own Gemini key, and syncs the results to every device. Connected straight to ABS instead, the phone does that work itself. There is no Audiobook Companion account and nothing hosted by us. A PocketBase backend (payments) is a documented later phase (§10).

> Later sections describe the on-device pipeline, which applies when connected straight to ABS. The server runs the same job pipeline; see `server/README.md` and `server/API.md`.

---

## 2. Personas & primary journeys

**P1 — The self-hoster (primary).** Runs ABS on a home server/NAS. Technically comfortable (can obtain a Gemini API key), privacy-conscious, listens 5–15 h/week. Wants their library enriched without their audio leaving their control.

**P2 — The household member.** Uses a family member's ABS server with their own ABS login. Less technical; may skip the companion features entirely and use it as just a great ABS player. The player must be first-class on its own.

**Journeys:**
- **J1 Connect → first unlock:** install → enter Companion server URL + ABS credentials → onboarding (pick art style; speech model and Gemini key only when connected straight to ABS) → add current book to companion → press play → *first character unlocks before chapter 1 ends* (§6.10).
- **J2 Daily listening:** open app → Continue hero → full player → companion content unlocks as they listen; progress syncs back to ABS so other clients stay consistent.
- **J3 Browsing the companion:** between sessions, explore characters/places/chapters heard so far; open a character to see their portrait, evolving bio, and "appears in" chapters; jump back into audio via "Listen from here."

---

## 3. Feature specifications by screen

Nine screens. Phone navigation: bottom 3-tab bar (**Library · Queue · Settings**) + mini-player; Book Detail / Character / Chapter / Player push on a stack. Tablet layout (from the web prototype): persistent 232 px sidebar + docked bottom player bar + sidebar processing widget; same screens reflow via intrinsic grids (`auto-fill minmax(...)`) rather than media queries.

### 3.1 Connect

- Fields: **Companion server URL** (placeholder `https://companion.example.com`; default port 8484; an ABS address is accepted too and selects on-device processing), **Username**, **Password** of the ABS account (obscured — the web prototype's plaintext password field is a prototype bug, not spec).
- Validation: non-empty URL/username with inline errors; URL scheme allowlist (`https` default; plain `http` allowed only via an explicit "connect insecurely to a local server" confirmation, flagged in Settings thereafter — self-hosted LAN reality, see §7 security).
- On submit: `GET /healthz` tells a Companion server from plain ABS → `/login` (proxied to ABS) → store token in secure storage → route to Onboarding (first run) or Library.
- Error states: unreachable host, bad credentials, TLS failure (distinct messages).
- Copy direction (adapted from prototype): *"See the story you're hearing. Connect to your Companion server and sign in with your Audiobookshelf account. Every book gets a transcript, a cast of characters and illustrated chapters."*

### 3.2 Onboarding (3 steps)

Through a Companion server only the art style and summary are shown: the server has its own speech model and Gemini key.

1. **Speech model.** Card picker with honest size/speed/accuracy pips and download manager (progress, byte readout, ETA, cancel, resumable). See throughput table §6.8 — **Small (quantized) is the recommended default**; Medium carries a "flagship phones, slower than real-time at high listening speeds" warning; Large is labeled "overnight, plugged in" (see Open Questions §11).
2. **Gemini API key.** Paste field + "where do I get this?" link; a validation call (cheap text ping) confirms the key before continuing; key goes to secure storage only. Art style choice: **Storybook / Painterly / Ink** ("applies to newly processed books").
3. **Ready.** Summary card + optional "Start with the book you're listening to now" toggle (pre-queues it; unchecked starts with the queue paused).

Skippable: users can decline the companion setup and use the app as a player; onboarding is re-enterable from Settings.

### 3.3 Library

- Cover grid (real ABS covers, 2:3), `auto-fill minmax(150px, 1fr)` on tablet, 3-up on phone; title/author/status captions.
- **Views:** All / By series (series groups sorted, members by series number, standalones last). **Filters:** Illustrated / Processing / All. **Search** over title + author (collapsed behind a ⌕ toggle on phone).
- **Continue hero:** current book, chapter, resume button.
- **Per-book pipeline badge:** `Ready` / `{n}% drawn` / `Queued` / `Paused · 18%` (accent color while in flight). Tapping a queued/paused book routes to Queue; otherwise Book Detail.
- Books are not auto-processed: an explicit **"Add to companion"** action on Book Detail enqueues a book (storage and quota are finite).

### 3.4 Book Detail

- Hero: cover, title, author, series chip, duration, Resume button.
- **Spoiler scrubber:** the signature waveform strip (48 bars phone / 96 tablet) with a draggable accent playhead over the *furthest-listened* position. Caption: *"Drag the line — anything past it stays sealed until you hear it."* (or *"Spoiler protection is off — everything is visible."*). Scrubbing forward is a deliberate act of self-spoiling and advances `furthest_position`.
- **Three tabs:**
  - **Characters** — art-card grid; unlocked cards show name and role, plus the portrait once the chapter that introduces them is finished. Locked: dashed border, `?`, "Meet in Ch. n." Art not yet generated: halftone placeholder + "drawing…".
  - **Chapters** — rows with chapter-art thumb, `CH. NN` mono tag, title, badge (`NOW` current, `✓` finished). Locked rows: "Unlocks at HH:MM:SS."
  - **Places** — landscape art cards, "First seen Ch. n." Locked: collapsed dashed strip, "A place you'll reach in Ch. n."

### 3.5 Character page

- 4:5 portrait (slight tilt, per design system), name, "`{role} · first heard Ch. n, HH:MM:SS`".
- **Versioned description:** the bio shown is the newest version whose `as_of_chapter ≤` the last chapter heard to its end — it visibly evolves as the user listens (§6.6). Before that: "More about them unlocks when you finish Ch. n."
- **Appears in:** chip list of unlocked chapters + a dashed "+ later, sealed" chip when more exist.
- **Other looks** (not built yet, so the section is hidden): 3 alternate portraits (3:4), generated lazily (§6.7) — "drawing…" placeholders until ready, with an on-demand generate affordance.

### 3.6 Chapter page

- Chapter art hero, `CH. NN · HH:MM:SS · duration` mono line, title, one-line summary. Art and summary unlock when the chapter is finished.
- **In this chapter:** circular avatars of unlocked characters appearing in the chapter.
- **From the transcript:** 3–4 timestamped excerpt lines (mono timestamp gutter).
- **▶ Listen from here:** seeks to chapter start, starts playback, opens player.

### 3.7 Full Player (+ mini-player / docked bar)

- **Phone:** full-bleed chapter art (tap to expand full-screen with current-caption line; tap/Esc closes), "IN SCENE" row of up to 5 unlocked character avatars for the current chapter (tap → character page), chapter + book title, progress bar with drag-scrub, mono time row (`elapsed · CH. n/total · -remaining`), transport (skip-back / play-pause / skip-forward at 64 px targets), volume slider, utility row: ❝ transcript toggle · speed · ☰ chapters.
- **Tablet:** two-pane — art left; IN SCENE + always-visible live transcript right. Docked player bar persists across screens (thumb, titles, scrub, times, transport, volume).
- **Live transcript:** 5 lines phone (overlay) / 8 lines tablet; current line highlighted, past dimmed; **tap a line to seek**. Lines come from real whisper segments (not the prototype's fixed 12 s cadence).
- **Speed:** cycle 1 / 1.25 / 1.5 / 2 (hold or long-press opens a finer slider 0.8–3.0 — net-new, low cost, frequently requested in audiobook apps).
- **Skip:** ±N where N is the Settings skip amount (5/10/15/20/30 s), labels bound to the setting.
- **Chapter navigation:** previous/next chapter buttons (the prototype computed `nextChapter` but never wired it — v1 wires it, in the chapter chip area).
- **Sleep timer (net-new vs prototype):** 5/10/15/30/45/60 min + **end of chapter**; fade-out over the final 20 s; shake-to-extend optional later.
- **Unlock toasts:** `✦ New character: {name}` / `✦ Chapter unlocked: {title}` fire when the playhead crosses `first_heard_at` — gated on audio position, never on image readiness (art pops in when ready).
- **System integration:** lock-screen/notification controls (play/pause, skip ±N, chapter art + chapter title), headset/BT controls, audio focus/interruption handling, position reported to ABS session sync.
- Deferred: bookmarks, EQ/volume boost, Cast/AirPlay, CarPlay/Android Auto beyond the standard media session (§10).

### 3.8 Processing Queue

Represents the pipeline of §6 truthfully — per-chapter and playhead-driven, not the prototype's monolithic 5 stages:

- **Hero card:** current book, overall %, big status line ("Transcribing Ch. 7 · drawing Ch. 5 art"), **Pause/Resume**.
- **Stage list** (kept from the prototype, re-grounded per-chapter): Download audio → Transcribe → Find characters & places → Draw chapters → Draw portraits; each shows a status dot (✓ / • active / waiting) and a live note ("Ch. 7 of 24", "8 characters · 6 places", "3 of 8 portraits").
- **Context chips:** `On this device` · `⚡ Charging` / `🔋 Paused on battery` (when the charging gate applies) · thermal state when throttled.
- **Quota-wait state:** when the Gemini daily ledger is exhausted, image stages show *"Daily image quota used — resumes at HH:MM"* instead of silently erroring (§6.9).
- **Up next:** reorderable list of queued books with per-book status (`Paused · transcribed 18%`, `Queued · 9h 48m`); drag to reprioritize; per-book pause/remove.
- **iOS notice (honest copy):** *"iOS processes while you listen or while the app is open. Plug in and leave this screen open for fastest results."* (§6.8).

### 3.9 Settings

- **Server card:** status dot (red when the Companion server is unreachable), URL, where books are processed, "Signed in as {user} · {n} books", Sign out (clears token; keeps local companion data with a confirm-on-signout note).
- **Companion:**
  - **Spoiler protection** toggle (global; per-book override is a later phase).
  - **Gemini API key:** masked display, replace/rotate, re-validate; remove key (pauses generation jobs).
  - **Speech model:** current model + size, Change (re-enters model picker), delete models.
  - **Art style:** Storybook / Painterly / Ink — applies to newly processed books.
  - **Processing gates:** "Only process while charging" (default ON for cold work), "Download on Wi-Fi only" (default ON).
- **Playback:** skip amount (5–30 s), default speed.
- **Appearance:** Light / Dark / System; accent picker (6 swatches, §4).
- **Storage:** total + stacked breakdown (**Models / Audio / Art / Transcripts**), per-book list with sizes, delete-companion-data per book, clear ephemeral cache. (Net-new vs prototype, which had no delete actions.)
- **About:** version, licenses, privacy summary ("your audio and transcripts never leave this device; entity extraction and art use your Gemini key").

---

## 4. Design system

Neo-brutalist "inked sketchbook" (full token values live in the prototypes and in `core/design_system/`):

- **Surfaces:** cream paper / near-black ink; every card has a 1.5 px ink border and a **hard offset shadow** (`2px 2px 0`–`3px 3px 0`, zero blur). Press states translate the element into its shadow; hover (pointer devices) lifts it. Radii 6–16 px. Hero/portrait art tilted ±1–2°.
- **Tokens (light/dark):** `bg #f7f5f0/#16141b · ink #17151c/#f2efe9 · muted #6b6676/#a6a1ae · card #ffffff/#211e27 · ph #e6e2d9/#2a2731 · ph2 #d6d2c8/#322e3a · dot · dash · tickoff · inv`.
- **Accents (user-picked, 6):** Cobalt `#3b4fe0/#8d9bff` · Coral `#d9482b/#ff8a70` · Jade `#17876a/#4fd1a8` · Violet `#7446d8/#b49bff` · Plum `#a8326e/#f080b8` · Pink `#d6338a/#ff8fc8` (second value = dark-mode text variant). **Decision: cover art does *not* drive UI theming** — it styles generated imagery only.
- **Type:** Fredoka 500–700 (display/titles/buttons), Geist (body/UI), IBM Plex Mono 500 (timestamps, `CH. NN` tags, captions, eyebrow labels; `letter-spacing .08em`). Fonts bundled as assets (offline app — no runtime font fetching).
- **Placeholders:** halftone dot field over paper tone (`radial-gradient` dots on `ph/ph2`) with a mono micro-label — used for not-yet-generated art and loading states.
- **Implementation:** a `ThemeExtension<NeoTokens>` carries all of the above; core widgets `NeoCard / NeoButton / NeoChip / NeoProgress / NeoToggle` render the system; feature code consumes tokens only, never raw colors.

---

## 5. Data model

Local DB: **Drift** (SQLite). IDs are client-generated UUIDs; every row carries `updated_at` (PocketBase sync seam).

| Table | Key columns |
|---|---|
| `servers` | id, base_url, username, abs_user_id *(token in secure storage, keyed by server id)* |
| `books` | id, server_item_id, title, author, series, series_num, cover_path, duration_ms, **furthest_position_ms**, current_position_ms, art_style, companion_status, added_at |
| `chapters` | book_id, idx, title, start_ms, end_ms, summary, state |
| `audio_files` | book_id, abs_file_id, local_path?, bytes, download_state |
| `transcript_segments` | book_id, chapter_idx, start_ms, end_ms, text *(indexed on book_id+chapter_idx)* |
| `entities` | id, book_id, kind{character\|place}, canonical_name, role, first_heard_ms, first_chapter_idx, possible_alias_of? |
| `entity_aliases` | entity_id, alias |
| `entity_mentions` | entity_id, chapter_idx, quote, at_ms |
| `entity_versions` | entity_id, **as_of_chapter**, descriptor, description |
| `assets` | id, book_id, type{chapter_art\|portrait_primary\|portrait_alt\|place_art}, owner_id, **cache_key**, local_path, state |
| `jobs` | id, book_id, chapter_idx?, type, state, priority, attempt, next_retry_at, error, payload_json, updated_at |
| `quota_ledger` | model, utc_date, used |

**File layout:** `appSupport/models/*.bin` (whisper models) · `appDocs/books/<id>/audio/` (evicted after transcription unless "keep for offline") · `appDocs/books/<id>/art/` · `tmp/wav/` (ephemeral chapter WAVs, deleted post-transcription).

**Core invariants:**
- **Spoiler gate:** `unlocked(t) = !spoilerProtection || t ≤ furthest_position_ms`. Enforced in the repository layer — widgets can never query sealed data.
- **Progress is monotonic:** `furthest_position = max(local furthest, ABS server position)`; scrubbing backward never re-seals content. Current position syncs both ways with ABS, offline-first: every listen is a local session pushed when ABS can be reached, and the most recent listening on any device wins.
- **Summaries, descriptions and all art wait for the end of their chapter:** they are made from the whole chapter, so UI shows a summary, chapter art, portraits, place art, and the entity version with the greatest `as_of_chapter`, only for chapters heard to the end. Only name and role unlock at first-heard.

---

## 6. Processing pipeline (the optimized flow)

### 6.1 Principle: the playhead is the scheduler

The naive flow — download the whole book, transcribe all 14 hours, extract everything, draw 24 chapter images and all portraits — costs many hours of phone compute before the user sees anything. But spoiler gating means **content beyond the playhead has no value until it's heard**. So the pipeline never "processes the book"; it **stays N chapters ahead of the furthest-listened position** (hot window, default N = 2). Everything else is *cold* work that runs opportunistically (charging + Wi-Fi).

Second principle: **listening keeps the pipeline alive.** On iOS, the background-audio session during playback keeps the process running, so whisper transcribes chapter N+1 while the user hears chapter N. The small model outpaces even 2× listening speed, so a lead established in the first minutes is never lost.

### 6.2 Per-chapter job DAG

Every unit of work is a persisted, idempotent **job row** keyed `(book_id, chapter_idx, job_type)`:

```
download_audio_file (per ABS audio file)
  └→ extract_chapter_wav        (ffmpeg: -ss/-to → 16 kHz mono s16 WAV)
       └→ transcribe_chapter    (whisper isolate, ~10-min checkpointed chunks)
            └→ extract_entities + summarize_chapter   (ONE Gemini text call)
                 ├→ generate_chapter_art              (Gemini image + cover style ref)
                 ├→ generate_portrait_primary         (per newly seen character)
                 ├→ generate_portrait_alts ×3         (cold)
                 └→ generate_place_art                (per newly seen place)
```

States: `pending → ready → running → done | failed(attempt, next_retry_at) | paused`. On app start, orphaned `running` jobs reset to `ready`. Pause/Resume is a scheduler flag checked between jobs and between transcription chunks.

### 6.3 Scheduler & concurrency lanes

A single Dart scheduler loop recomputes priorities whenever the playhead moves, a job finishes, or power/connectivity changes. Priority = distance from the furthest-listened chapter, ascending; hot-window jobs run any time the app can run; cold jobs require the charging gate. The user's Up-next ordering sets book-level priority.

Lanes: **1 whisper lane** (one long-lived background isolate holding the loaded model — never reload per chapter) · **2 download lanes** (`background_downloader`; native downloads survive app death) · **1 Gemini text + 1 Gemini image lane** behind token buckets · **1 ffmpeg lane**.

### 6.4 Download & preprocessing

Chapters are timestamps; downloads are files. Policy: download ABS audio files file-by-file in listening order. A single-file M4B means one large download before transcription starts — begin it at "Add to companion" time; *streaming playback via the ABS play session is independent and immediate*, so listening never waits on the pipeline. No HTTP-range chapter slicing in v1 (fragile across containers). Per chapter, ffmpeg extracts a 16 kHz mono PCM WAV (`-ss/-to`); WAVs are ephemeral. Audio files are deleted after their last chapter transcribes unless "keep for offline playback."

### 6.5 Transcription

whisper.cpp via the `whisper_ggml` package in a dedicated isolate; 4 threads foreground, 2 when backgrounded-during-playback or thermally throttled; built-in VAD skips silence. Chapters are processed in ~10-minute chunks whose segments are committed to the DB on completion — a kill mid-chapter loses ≤ 10 minutes of compute, and chunk boundaries double as cancellation points. Model downloads are resumable and SHA-256 verified; **ship quantized models (q5/q8)** as the actual tiers.

### 6.6 Entity extraction: the rolling registry

**One Gemini text call per chapter** (structured output via `responseSchema`), input = chapter N transcript + the **compact registry**: all entities known as of chapter N−1 (`{id, canonical_name, aliases, kind, one_line_descriptor, last_seen_chapter}` — ~2–4 k tokens even for long books). Output = chapter summary + `mentions[]`: `{registry_id|null, surface_name, is_new, kind, role, first_mention_quote (verbatim ≤12 words), updated_descriptor, description_as_of_now}`.

- **Dedup:** the model resolves aliases ("Liz" = "Elizabeth Bennet") because the registry is in context. Deterministic post-pass normalizes names; auto-merge only when the model returned an existing `registry_id`; ambiguous cases become new entities with `possible_alias_of` (kept separate in v1; merge affordance later).
- **Timestamps are never model-generated:** the verbatim `first_mention_quote` is located in the chapter's transcript segments (fuzzy substring) → segment start = `first_heard_at`; fallback = where the name is first spoken, then the chapter end.
- **Spoiler safety is structural:** the model physically never receives text beyond chapter N, so summaries and `description_as_of_now` cannot leak. Each chapter's description is stored as a new `entity_versions` row — bios evolve with the story for free.

### 6.7 Image generation: lazy and playhead-gated

Model: Gemini image generation (gemini-2.5-flash-image class) via REST; multimodal input = style-prompt (per Art style, versioned prompt templates) + **book cover bytes as style reference** + (for alt looks) the primary portrait as identity reference.

- **Chapter art:** only for chapters in the hot window (caps upfront cost at ~3 images vs 24).
- **Primary portraits / place art:** queued when `first_heard_at` is within ~10 min of the playhead or already unlocked.
- **Alt looks (×3):** cold — charging + Wi-Fi, or on-demand from the character page.
- Unlock toasts never wait for images; sealed-card → text-card → art-pops-in is the designed progression.

### 6.8 Platform execution (honest)

| | Android | iOS |
|---|---|---|
| Backgrounded, playing | Foreground media session + processing continues | **Background-audio keeps process alive** → whisper runs (reduced threads) |
| Backgrounded, not playing | **Foreground service** (`dataSync` type, Android 14+) with queue-mirroring notification | `BGProcessingTask` opportunistic top-ups only (minutes, not hours) — a bonus, never a promise |
| Foreground | Full speed | Full speed; "Preparing your companion" state with optional keep-awake |
| Gates | Cold work requires charging (default, user-overridable); thermal headroom throttles whisper threads | Same, via `thermalState` |

**Honest throughput (flagship: A17 Pro / Snapdragon 8 Gen 3 class, CPU+NEON; mid-range ≈ half):**

| Tier | Size (quantized) | Real-time factor | 14 h book total | Positioning |
|---|---|---|---|---|
| Small | ~466 MB | ~2–4× faster than real-time | ~4–7 h compute | **Default.** Stays ahead even at 2× listening |
| Medium | ~1.5 GB | ≈ real-time | ~14–21 h | Flagship + charging; warns it can fall behind at ≥1.25× |
| Large | ~3.1 GB | Much slower than real-time | Days | "Overnight, plugged in" label — candidate to cut (§11) |

The PRD-level expectation to set everywhere (onboarding copy, queue screen): **on iOS, companion content is produced while you listen or while the app is open.** Cloud processing (PocketBase phase) is the eventual fix for "process 5 books overnight."

### 6.9 Gemini quota, retries, caching

- Per-model **token-bucket rate limiter** + persisted **daily quota ledger** (UTC midnight reset). Exhausted ledger ⇒ image jobs held with a visible "resumes at HH:MM" — never silent 429 churn. Free-tier limits are volatile (re-verify at launch); the ledger values are remote-config-able constants.
- 429/5xx → exponential backoff + jitter, honor `Retry-After`. Permanent 4xx (bad key, safety block) → failed with user-facing reason; safety-blocked image prompts retry once sanitized, then show a placeholder.
- **Content-hash caching:** text keyed `(transcript_hash, registry_hash, prompt_version, model)`; images keyed `(prompt_hash, art_style, cover_hash, model)`. Retries, re-adds, and reinstalls become no-ops.

### 6.10 Cold-start timeline (the headline)

Add book → tap play: **streaming starts in seconds.** In parallel: file 1 downloads (~1–3 min Wi-Fi) → ch. 1 WAV (~10 s) → ch. 1 transcribed (40-min chapter ÷ ~3× RT ≈ 13 min) → entities + summary (~15 s) → ch. 1 art + first portraits (~1–2 min, rate-limited). **First unlock toasts land well before the user finishes chapter 1.** That is the pipeline's defining NFR.

---

## 7. Non-functional requirements

- **Time-to-first-value:** first unlock before end of chapter 1 (flagship, Wi-Fi, small model, ≤45-min chapter).
- **Performance:** cold start < 2 s; player control response < 100 ms; 60 fps on library/detail scrolling; transcript overlay updates without jank.
- **Security — OWASP MASVS-L1 alignment:** secrets (ABS token, Gemini key) only in platform secure storage (Keychain `whenUnlockedThisDeviceOnly` / Android EncryptedSharedPreferences); TLS by default with frictioned, visible LAN-HTTP opt-in; certificate validation never disabled; all Gemini responses schema-validated before persisting; server URL input validated (scheme allowlist, no embedded credentials); logs scrub tokens/keys/auth URLs; no secrets in crash reports; transcripts and generated art stay on the user's own device and Companion server — the only egress is transcript text (and audio, when Gemini transcription is chosen) to the user's own Gemini key; the Companion server relays ABS credentials without storing or logging them.
- **Privacy:** no analytics in v1; a plain-language privacy summary in Settings → About.
- **Accessibility:** WCAG AA contrast in both themes (accent-on-paper combinations audited); dynamic type throughout; screen-reader semantics for sealed cards ("Locked — keep listening to meet this character"); reduced-motion variant of unlock toasts and press animations; 44 pt minimum touch targets.
- **Resilience:** every pipeline stage resumable after force-kill; airplane-mode mid-pipeline degrades gracefully (local stages continue, network stages queue); storage-full handled with a clear budget prompt.
- **Battery/thermal:** cold processing never runs off-charger by default; whisper threads throttle on thermal warnings; the queue surfaces why it slowed down.

---

## 8. ABS API surface (v1)

Same paths in both modes: the Companion server proxies `/login`, `/auth/*` and `/api/*` to ABS; its own routes are under `/companion/` (`server/API.md`).

`POST /login` (→ user + token) · `GET /api/libraries` · `GET /api/libraries/{id}/items` (paginated, series) · `GET /api/items/{id}?expanded=1` (→ chapters[], audioFiles[], metadata) · `GET /api/items/{id}/cover` · `POST /api/session/local-all` (listening, on- and offline) · `GET/PATCH /api/me/progress/{itemId}` · `GET /api/items/{id}/file/{fileId}` (stream and download). Single server, single library selection in v1; multi-server later.

---

## 9. Build phases

| Phase | Scope | Milestone |
|---|---|---|
| 0 | Repo scaffold, CI (analyze+test), design system (NeoTokens, core widgets, goldens), adaptive go_router shell, Drift + secure storage wiring | Themed empty app, both form factors |
| 1 | Connect/login, library browse (covers/series/search), book detail shell, streaming player + audio_service lock-screen + sleep timer, ABS progress sync both ways | **A competent ABS client** — shippable even if the companion slips |
| 2 | background_downloader, ffmpeg chapter extraction, model manager, whisper isolate w/ checkpointed chunks, jobs table + sequential scheduler, Queue screen v1 | Chapter transcripts visible (debug view + live transcript in player) |
| 3 | Gemini text client, rolling registry + versioned descriptions, 3 tabs with sealed/unlocked states, unlock toasts, quote-anchored timestamps | **Core loop works, text-only** |
| 4 | Gemini image client + cover style ref, chapter art, lazy portraits/alts/places, quota ledger + rate limiter + retry UX, art styles end-to-end | Illustrated companion |
| 5 | Priority scheduler w/ hot window + playhead reprioritization, Android foreground service, iOS playback-processing + BGTask top-up, pause/resume/up-next, gates, kill-resume torture tests | Pipeline hardened |
| 6 | Onboarding, settings complete, accessibility pass, empty/error states, mid-range-Android profiling, MASVS self-assessment, store prep | v1 release |

Phases 3–4 may overlap; 5 waits for 3.

---

## 10. Out of scope (v1) / later phases

- **PocketBase backend:** payments/entitlements only (the prototype's Premium/$6.99/40-hr model). Sync of companion data and off-device processing, the answer to iOS background limits, are covered by the self-hosted Companion server. v1 builds the seams: all repositories are abstract interfaces with local impls; client-generated UUIDs + `updated_at` on every row; `AiProvider` interface (local Gemini REST today, remote later); `EntitlementService` interface with an `AlwaysEntitled` v1 impl gating "add to companion" and model tiers.
- **Web & desktop** targets (web = player/viewer once sync exists).
- **Scenes as a distinct entity** (multiple scenes per chapter with own art/summary) — v1's chapter art is the scene illustration.
- Bookmarks & notes, per-book spoiler override, entity merge UI, multi-provider AI, multi-server/multi-library, podcasts, CarPlay/Android Auto beyond the standard media session, Cast/AirPlay, cover-derived UI theming.

## 11. Open questions & risks

**Top risks:** (1) iOS background compute — mitigated by process-during-playback, truly fixed by cloud phase; (2) Gemini free-tier volatility — ledger UX + caching + `AiProvider` seam; (3) native-dependency fragility (`whisper_ggml`, `ffmpeg_kit_flutter_new` are small-maintainer forks) — abstract behind interfaces, pin versions, keep a vendor-own-FFI escape hatch; (4) entity-merge error rate across 40-chapter books — conservative merging, `possible_alias_of`, per-chapter versioning limits blast radius; build an eval set from 2–3 public-domain audiobooks in Phase 3; (5) thermals on mid-range devices — small-model default, thread throttling, mid-range profiling as a Phase 6 gate.

**Open:** cut the Large model tier or keep with "overnight" label? Series-level entity sharing (same characters across books)? Behavior when a book's audio is re-encoded server-side (hash mismatch ⇒ reprocess policy)? Non-English books (multilingual whisper models are larger; Gemini prompts need language detection)? Gemini key onboarding when the free tier is already exhausted that day?

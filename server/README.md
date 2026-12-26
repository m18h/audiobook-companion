# Companion server

A small Go service that runs in front of your [Audiobookshelf](https://www.audiobookshelf.org/)
(ABS) server. The Audiobook Companion app connects only to this server: sign-in, library, covers
and audio are proxied to ABS, and it does the heavy lifting so phones don't
have to:

1. **Downloads** the book's audio files from ABS (with the server's own ABS API key).
   Chapters are the ones ABS shows, also when they all sit in one M4B; a book
   without chapters gets one per audio file.
2. **Transcribes** it — on your hardware via a whisper.cpp `whisper-server`
   sidecar (default), or through your Gemini key (`COMPANION_TRANSCRIBER=gemini`,
   uploads audio to Google). The book's title, author and the names found so far
   go along as spelling hints.
3. **Extracts** characters and places per chapter with Gemini: a rolling entity
   registry, conservative merges (auto-merge only on a model-returned registry
   id), timestamps anchored to verbatim quotes (never model-generated), and the
   model never sees text beyond the chapter it is processing.
4. **Draws** chapter art, portraits and places with the Gemini image model,
   using the book's cover (plus its nearest series siblings' covers) as style
   references.

The app syncs the results (`GET /companion/books/{id}/companion`, delta sync
by rev/epoch) and gates spoilers on the device by each listener's own furthest
position.

Everything the app does goes through this server, so when it is down the app can't
sign in, browse or download. Already synced companion text stays readable.

Jobs form a per-chapter DAG (`downloadFile → transcribeChapter →
extractEntities → generateImages`) in SQLite and run one at a time: cheap text
extraction first, then downloads, then transcription, paid art last. Each job
retries up to 3 times (5 s × attempt backoff); Gemini rate limits wait 30 s
without burning an attempt; safety refusals and billing errors fail once and
are never retried. A restart resumes everything: orphaned `running` jobs go
back to `pending`, failed jobs are re-armed, and transcription resumes from
the last finished ~10-minute chunk.

## Configuration

| Variable | Default | |
|---|---|---|
| `COMPANION_LISTEN` | `:8484` | HTTP listen address |
| `COMPANION_DATA_DIR` | `./data` (`/data` in Docker) | SQLite DB, audio cache, transcription checkpoints, generated images |
| `COMPANION_ABS_URL` | — **required** | ABS base URL as reachable from the server (`http(s)://`, no credentials) |
| `COMPANION_ABS_API_KEY` / `_FILE` | — **required** | ABS API key for background work (downloads, covers, item metadata) |
| `COMPANION_GEMINI_API_KEY` / `_FILE` | — | Your Gemini key. Without it, extraction and image jobs wait in `waitingKey` |
| `COMPANION_TRANSCRIBER` | `whisper` | `whisper` (sidecar) or `gemini` (needs the Gemini key; sends audio to Google, ~$0.06/audiobook-hour) |
| `COMPANION_WHISPER_URL` | — (required for `whisper`) | `whisper-server` base URL, e.g. `http://whisper:8080` |
| `COMPANION_IMAGES` | `true` | Generate companion art (paid, ~$0.034/image at 1K; no free tier) |
| `COMPANION_IMAGE_DRY_RUN` | `false` | Log every image prompt but skip the paid call |
| `COMPANION_DEBUG` | — | `1` enables debug logs (per-request lines) |

`*_FILE` variants read the secret from a file (Docker secrets); set one form
or the other, not both. The server exits at startup with every config problem
listed when something required is missing or malformed. It also needs
`ffmpeg` on `PATH`.

Secrets never reach the logs: the logger scrubs the configured keys verbatim
plus bearer tokens, JWTs, Google API keys and credentialed URLs. The Gemini
key is sent only in the `x-goog-api-key` header.

Model ids live in one place (`internal/gemini/client.go`): transcription
`gemini-3.5-flash-lite`, characters and places `gemini-helium` (one call per
chapter), images `gemini-nano-banana-2.1`. Image prompts are
versioned (`images.PromptVersion`) and part of every image cache key, along
with the art style, the whole cover reference set and the model.

## Creating an ABS API key

In Audiobookshelf (v2.26+): **Settings → API Keys → Add API Key**. Give it a
name ("Companion server"), no expiry, and act as a user that can see every
library you want processed (an admin, or a dedicated user with access to those
libraries). Copy the key — ABS shows it once.

## Sign-in and exposure

This server has no accounts of its own. Users enter this server's address in the app and
sign in with their ABS username and password; `/login`, `/logout`, `/auth/*`,
`/status` and `/api/*` are forwarded to ABS with the caller's own credentials,
never with the server's API key. For its own `/companion/*` routes the server checks
the bearer token against ABS (`/api/me`) and each book against that user's access
(`/api/items/{id}`), caching positive answers for 5 minutes.

- ABS passwords pass through this server (they are never stored or logged). Put it
  behind TLS if it is reachable from outside your LAN.
- ABS only has to be reachable from this server, not from the phones. The ABS web
  UI is not proxied; browsers and other ABS apps keep using ABS directly.
- ABS rate-limits logins by client IP, taken from `X-Forwarded-For`. Behind another
  reverse proxy, all users share that proxy's IP.

## Running locally (macOS)

Build whisper.cpp's server from the vendored checkout (Metal is enabled by
default on Apple Silicon) and fetch a model:

```bash
cd ../third_party/whisper.cpp
cmake -B build -DWHISPER_BUILD_SERVER=ON
cmake --build build -j --config Release --target whisper-server
./models/download-ggml-model.sh large-v3-turbo     # → models/ggml-large-v3-turbo.bin
./build/bin/whisper-server --host 127.0.0.1 --port 8080 \
  -m models/ggml-large-v3-turbo.bin -l auto
```

Then, in `server/`:

```bash
brew install ffmpeg      # if needed
export COMPANION_ABS_URL=http://localhost:13378
export COMPANION_ABS_API_KEY=...            # see above
export COMPANION_GEMINI_API_KEY=...         # optional
export COMPANION_WHISPER_URL=http://127.0.0.1:8080
make run                                  # builds bin/companion-server, data in ./data
```

`make test`, `make vet` and `make build` cover the rest; all tests use fakes
(no network). The ffmpeg chunking test runs only when ffmpeg is installed.

## Docker Compose

`compose.example.yaml` runs the server and a `whisper-server` sidecar from the
official `ghcr.io/ggml-org/whisper.cpp` image against an existing ABS:

```bash
cp compose.example.yaml compose.yaml
mkdir -p secrets
printf '%s' '<ABS API key>'    > secrets/abs_api_key
printf '%s' '<Gemini API key>' > secrets/gemini_api_key
chmod 644 secrets/*            # readable by the container's uid 10001
docker compose run --rm whisper "./models/download-ggml-model.sh large-v3-turbo /models"
docker compose up -d
```

- GPU transcription: switch the sidecar image to `main-cuda` (NVIDIA; uncomment
  the `deploy` block) or `main-vulkan` (AMD/Intel; pass `/dev/dri`). ARM64
  hosts use `main-arm64` / `main-vulkan-arm64`.
- The model loads once at sidecar startup and stays loaded.
- `COMPANION_ABS_URL` is how the *container* reaches ABS: the ABS service name
  if they share a Docker network (see the commented `networks` block), or its
  public URL.
- Data (DB, images, checkpoints) lives in the `companion-data` volume.
- On a [Kanea](https://m18h.github.io/kanea/) node, start from
  `kanea.example.hcl` instead of Compose.

The image, `ghcr.io/m18h/audiobook-companion-server` (amd64 and arm64), runs as
a non-root user and exposes `8484`. `latest` is the newest release and `main`
the newest commit; `make docker` builds it locally.

## API

The full contract is in [API.md](API.md). Summary:

| Route | |
|---|---|
| `GET /healthz` | Liveness, `app: "audiobook-companion"`, `transcriber` / `geminiConfigured` (no auth) |
| `/login`, `/logout`, `/auth/*`, `/status`, `/api/*` | Proxied to ABS |
| `GET /companion/status` | Queue snapshot: pause flag, activity line, books with job states |
| `POST /companion/books/{id}/process` | Enqueue (or re-arm failed jobs) → `202` book |
| `POST /companion/books/{id}/reprocess` | `scope: all` (wipe, new epoch) or `images` (new art, new epoch) → `202` book |
| `POST /companion/pipeline/pause` · `/resume` | Server-wide pause, persisted across restarts |
| `GET /companion/books/{id}/companion?epoch=&since=` | Full or delta companion data |
| `GET /companion/books/{id}/images/{imageId}` | Image bytes (immutable per id) |

All `/companion/*` routes need `Authorization: Bearer <ABS access token>`. `401`
means ABS rejected that token — nothing else; `502` means ABS is unreachable
(or rejected the *server's* API key). JSON responses are gzipped when the
client sends `Accept-Encoding: gzip`; image bytes never are. Nullable fields
are JSON `null`, list fields are always `[]`.

Server behaviour where the contract leaves room:

- Missing/malformed `Authorization` → `401`.
- ABS `403` on the per-book item check → `404` (the token is fine; the user
  just can't see that book).
- `companion` / `images` for a book never processed here → `404`.
- `process` / `reprocess` body is optional; `artStyle` defaults to the book's
  stored style (`storybook` for new books); unknown styles or scopes → `400`.
  `process` on a known book also updates its art style for art not yet drawn.
- A book with no audio files → `422`. `reprocess` with `scope: images` while
  `COMPANION_IMAGES=false` → `409`.
- When a job fails for good, the jobs downstream of it in the same chapter are
  marked `failed` ("Skipped: this chapter’s … failed") so the book can settle as `failed`
  instead of hanging in `processing`; `process` or a restart re-arms them.
- `reprocess` cancels the book's running job (any job for `all`, the image job
  for `images`) before wiping, so stale results never land in fresh data.

# Diorama server ↔ app HTTP contract (v1)

JSON, camelCase keys, times in **milliseconds** on the global book timeline.
All `/api/*` routes require `Authorization: Bearer <ABS access token>` (the app's
own Audiobookshelf JWT).

## Auth rules (server)
- Validate the bearer by calling ABS `GET {ABS_URL}/api/me` with that token.
  Cache by sha256(token) for 5 minutes (never log/store the raw token).
- ABS answered 401/403 → server answers **401**. ABS unreachable/5xx → **502**.
  NEVER 401 for anything except "ABS rejected this token" — the app treats 401
  as "refresh the ABS token, retry once, else sign out".
- Book-scoped routes also check the user may see the item: ABS
  `GET /api/items/{id}` with the USER's token (cache 5 min per token+item);
  404 from ABS → server **404**.
- Background work (downloads, covers, item metadata) uses the server's own
  ABS API key (`DIORAMA_ABS_API_KEY`), never a user token.

## Routes

### `GET /healthz` (no auth)
```json
{"ok": true, "version": "0.1.0", "transcriber": "whisper" | "gemini",
 "geminiConfigured": true}
```

### `GET /api/status`
Whole-server queue snapshot (ids + states only, no content). Cheap; the app
polls it every few seconds while it has server work in flight.
```json
{
  "paused": false,
  "activity": "Transcribing Ch. 3 · 42%" | null,
  "transcriber": "whisper" | "gemini",
  "geminiConfigured": true,
  "books": [{
    "bookId": "li_…",
    "status": "queued" | "processing" | "ready" | "failed",
    "error": null | "…",
    "epoch": "uuid — changes whenever the book is wiped",
    "rev": 123,            // max row rev for this book (companion data)
    "updatedAt": 1766300000000,
    "jobs": [{
      "id": "uuid", "chapterIdx": 0,
      "type": "downloadFile" | "transcribeChapter" | "extractEntities" | "generateImages",
      "state": "pending" | "running" | "done" | "failed" | "waitingKey",
      "attempt": 0, "error": null, "updatedAt": 1766300000000
    }]
  }]
}
```

### `POST /api/books/{bookId}/process`
Body `{"artStyle": "storybook" | "painterly" | "ink"}`. Enqueue the book
(insert-or-ignore jobs per chapter; if the book already exists its failed jobs
are re-armed). `202` → the book object as in `/api/status`.

### `POST /api/books/{bookId}/reprocess`
Body `{"scope": "all" | "images", "artStyle": "…"}`.
- `all`: wipe every row + image file of the book, new `epoch`, enqueue fresh.
- `images`: delete image rows/files, re-arm `generateImages` jobs (same epoch;
  deleted images are reported via a full resync → bump epoch too).
`202` → book object.

### `POST /api/pipeline/pause` · `POST /api/pipeline/resume`
→ `{"paused": true|false}`. Server-wide (single-household server).

### `GET /api/books/{bookId}/companion?epoch=<epoch>&since=<rev>`
Delta sync of book-level companion data (NOT spoiler-gated: entities are
book facts shared by every listener; each client gates by its own furthest
position in its repository layer).
- `epoch` missing/mismatched or `since` missing → `"full": true`, all rows.
- Otherwise only rows with `rev > since`.
```json
{
  "bookId": "li_…", "epoch": "uuid", "rev": 456, "full": false,
  "status": "processing",
  "chapters": [{"idx": 0, "title": "…", "startMs": 0, "endMs": 1, "summary": "…"}],
  "segments": [{"chapterIdx": 0, "startMs": 0, "endMs": 1, "text": "…"}],
  "entities": [{"id": "uuid", "kind": "character" | "place", "name": "…",
                "role": "…", "firstHeardMs": 0, "firstChapterIdx": 0,
                "aliases": ["…"], "chapterIdxs": [0, 2]}],
  "versions": [{"entityId": "uuid", "asOfChapter": 0,
                "descriptor": "…", "description": "…"}],
  "images": [{"id": "uuid", "kind": "chapterArt" | "portrait" | "placeArt" | "altLook",
              "targetId": "…", "chapterIdx": 0, "variantIndex": 0,
              "cacheKey": "…", "mimeType": "image/png"}]
}
```
Upsert keys on the client: chapters `(idx)`, segments `(chapterIdx, startMs)`,
entities `(id)`, versions `(entityId, asOfChapter)`,
images `(kind, targetId, variantIndex)`.

### `GET /api/books/{bookId}/images/{imageId}`
Raw image bytes, `Content-Type` = stored mime type. 404 if unknown.
Every written image gets a fresh id, so the bytes behind an id never change
(`Cache-Control: immutable`); a redraw arrives as a new id in the next delta.

## Errors
Non-2xx bodies: `{"error": "human readable"}`.

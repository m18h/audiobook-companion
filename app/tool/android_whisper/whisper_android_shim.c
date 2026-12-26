// Thin C shim over whisper.cpp (statically linked, CPU + Vulkan backends)
// so Dart FFI never has to mirror whisper's (version-sensitive) param
// structs. Android twin of ios/WhisperMetal/Sources/whisper_metal_shim.m —
// same wm_* surface, plus a use_gpu switch (Adreno drivers are flaky enough
// that GPU is probe-gated from Dart) and a device probe.
//
// Everything is linked into a single libcompanion_whisper.so: whisper_ggml
// (the CPU fallback plugin) already ships its own whisper lib, so unique
// naming avoids packaging collisions.
#include "whisper.h"
#include "ggml-backend.h"

#include <android/log.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// Raw stderr from .so's is invisible in logcat — route whisper's logging
// through the Android log so `flutter run` shows it.
static void wm_log(enum ggml_log_level level, const char *text, void *user) {
  (void)level;
  (void)user;
  __android_log_print(ANDROID_LOG_INFO, "whisper", "%s", text);
}

#define WM_LOGI(...) __android_log_print(ANDROID_LOG_INFO, "whisper", __VA_ARGS__)
#define WM_EXPORT __attribute__((visibility("default"))) __attribute__((used))

typedef void (*wm_progress_fn)(int32_t percent);

// ---------------------------------------------------------------------------
// Cached context (equivalent of keepModelLoaded) — keyed on path + gpu flag.
static struct whisper_context *g_ctx = NULL;
static char g_model_path[1024] = {0};
static int g_ctx_gpu = -1;

static struct whisper_context *get_context(const char *model_path,
                                           int use_gpu) {
  whisper_log_set(wm_log, NULL);
  if (g_ctx != NULL && g_ctx_gpu == use_gpu &&
      strncmp(g_model_path, model_path, sizeof(g_model_path)) == 0) {
    return g_ctx;
  }
  if (g_ctx != NULL) {
    whisper_free(g_ctx);
    g_ctx = NULL;
  }
  struct whisper_context_params cparams = whisper_context_default_params();
  cparams.use_gpu = use_gpu != 0;
  // Research note: flash attention on Adreno produces garbage output and
  // runs ~10x slower (whisper.cpp #3935) — keep it off on Android.
  cparams.flash_attn = false;
  g_ctx = whisper_init_from_file_with_params(model_path, cparams);
  if (g_ctx != NULL) {
    strncpy(g_model_path, model_path, sizeof(g_model_path) - 1);
    g_ctx_gpu = use_gpu;
  }
  return g_ctx;
}

// ---------------------------------------------------------------------------
// Minimal RIFF/PCM16 reader (ffmpeg on the Dart side always produces
// 16 kHz mono s16le, so no resampling here).
static float *read_wav_pcm16(const char *path, int *n_out) {
  FILE *f = fopen(path, "rb");
  if (f == NULL) return NULL;
  unsigned char hdr[12];
  if (fread(hdr, 1, 12, f) != 12 || memcmp(hdr, "RIFF", 4) != 0 ||
      memcmp(hdr + 8, "WAVE", 4) != 0) {
    fclose(f);
    return NULL;
  }
  uint16_t channels = 1;
  float *samples = NULL;
  *n_out = 0;
  for (;;) {
    unsigned char chunk[8];
    if (fread(chunk, 1, 8, f) != 8) break;
    uint32_t size = (uint32_t)chunk[4] | ((uint32_t)chunk[5] << 8) |
                    ((uint32_t)chunk[6] << 16) | ((uint32_t)chunk[7] << 24);
    if (memcmp(chunk, "fmt ", 4) == 0) {
      unsigned char fmt[16];
      size_t take = size < 16 ? size : 16;
      if (fread(fmt, 1, take, f) != take) break;
      channels = (uint16_t)(fmt[2] | (fmt[3] << 8));
      if (channels == 0) channels = 1;
      if (size > take) fseek(f, (long)(size - take), SEEK_CUR);
    } else if (memcmp(chunk, "data", 4) == 0) {
      int16_t *raw = (int16_t *)malloc(size);
      if (raw == NULL || fread(raw, 1, size, f) != size) {
        free(raw);
        break;
      }
      int frames = (int)(size / 2 / channels);
      samples = (float *)malloc(sizeof(float) * (size_t)frames);
      if (samples != NULL) {
        for (int i = 0; i < frames; i++) {
          // Downmix if ffmpeg ever hands us more than mono.
          int32_t acc = 0;
          for (int c = 0; c < channels; c++) acc += raw[i * channels + c];
          samples[i] = (float)(acc / channels) / 32768.0f;
        }
        *n_out = frames;
      }
      free(raw);
      break;
    } else {
      fseek(f, (long)size + (size & 1), SEEK_CUR);
    }
  }
  fclose(f);
  return samples;
}

// ---------------------------------------------------------------------------
static void progress_trampoline(struct whisper_context *ctx,
                                struct whisper_state *state, int progress,
                                void *user_data) {
  (void)ctx;
  (void)state;
  if (user_data != NULL) {
    ((wm_progress_fn)user_data)((int32_t)progress);
  }
}

static void json_escape_into(const char *src, char *dst, size_t cap) {
  size_t j = 0;
  for (size_t i = 0; src[i] != '\0' && j + 7 < cap; i++) {
    unsigned char c = (unsigned char)src[i];
    if (c == '"' || c == '\\') {
      dst[j++] = '\\';
      dst[j++] = (char)c;
    } else if (c < 0x20) {
      j += (size_t)snprintf(dst + j, cap - j, "\\u%04x", c);
    } else {
      dst[j++] = (char)c;
    }
  }
  dst[j] = '\0';
}

/// How many GPU devices ggml's registry sees (0 = Vulkan found nothing or
/// driver init failed cleanly). Touching the registry initializes Vulkan,
/// so Dart must only call this inside the probe window.
WM_EXPORT int32_t wm_gpu_device_count(void) {
  whisper_log_set(wm_log, NULL);
  int32_t gpus = 0;
  size_t n = ggml_backend_dev_count();
  for (size_t i = 0; i < n; i++) {
    ggml_backend_dev_t dev = ggml_backend_dev_get(i);
    enum ggml_backend_dev_type type = ggml_backend_dev_type(dev);
    // Mobile GPUs are unified-memory, so ggml reports them as IGPU.
    if (type == GGML_BACKEND_DEVICE_TYPE_GPU ||
        type == GGML_BACKEND_DEVICE_TYPE_IGPU) {
      WM_LOGI("gpu device: %s (%s)", ggml_backend_dev_name(dev),
              ggml_backend_dev_description(dev));
      gpus++;
    }
  }
  WM_LOGI("wm_gpu_device_count: %d of %zu devices", gpus, n);
  return gpus;
}

/// Transcribe a 16 kHz mono PCM16 WAV. Returns malloc'd JSON
/// `{"segments":[{"t0":cs,"t1":cs,"text":"…"},…]}` or NULL on failure.
WM_EXPORT char *wm_transcribe(const char *model_path, const char *wav_path,
                              const char *lang, int32_t n_threads,
                              int32_t use_gpu, wm_progress_fn progress) {
  WM_LOGI("wm_transcribe model=%s wav=%s gpu=%d", model_path, wav_path,
          use_gpu);
  struct whisper_context *ctx = get_context(model_path, use_gpu);
  if (ctx == NULL) {
    WM_LOGI("ERROR: context init failed");
    return NULL;
  }

  int n_samples = 0;
  float *samples = read_wav_pcm16(wav_path, &n_samples);
  if (samples == NULL || n_samples == 0) {
    WM_LOGI("ERROR: wav read failed (%d samples)", n_samples);
    free(samples);
    return NULL;
  }
  WM_LOGI("wav ok: %d samples (%.1f min)", n_samples,
          n_samples / 16000.0 / 60.0);

  struct whisper_full_params params =
      whisper_full_default_params(WHISPER_SAMPLING_GREEDY);
  params.language = lang;
  params.n_threads = n_threads > 0 ? n_threads : 4;
  params.print_progress = false;
  params.print_realtime = false;
  params.print_special = false;
  params.suppress_blank = true;
  params.progress_callback = progress_trampoline;
  params.progress_callback_user_data = (void *)progress;

  int rc = whisper_full(ctx, params, samples, n_samples);
  free(samples);
  if (rc != 0) {
    WM_LOGI("ERROR: whisper_full rc=%d", rc);
    return NULL;
  }
  WM_LOGI("whisper_full done, %d segments", whisper_full_n_segments(ctx));

  int n = whisper_full_n_segments(ctx);
  size_t cap = 256 + (size_t)n * 1024;
  char *out = (char *)malloc(cap);
  if (out == NULL) return NULL;
  size_t len = (size_t)snprintf(out, cap, "{\"segments\":[");
  char escaped[2048];
  for (int i = 0; i < n; i++) {
    const char *text = whisper_full_get_segment_text(ctx, i);
    int64_t t0 = whisper_full_get_segment_t0(ctx, i); // centiseconds
    int64_t t1 = whisper_full_get_segment_t1(ctx, i);
    json_escape_into(text != NULL ? text : "", escaped, sizeof(escaped));
    size_t need = strlen(escaped) + 96;
    if (len + need + 8 >= cap) {
      cap = cap * 2 + need;
      char *grown = (char *)realloc(out, cap);
      if (grown == NULL) {
        free(out);
        return NULL;
      }
      out = grown;
    }
    len += (size_t)snprintf(out + len, cap - len,
                            "%s{\"t0\":%lld,\"t1\":%lld,\"text\":\"%s\"}",
                            i == 0 ? "" : ",", (long long)t0, (long long)t1,
                            escaped);
  }
  len += (size_t)snprintf(out + len, cap - len, "]}");
  return out;
}

WM_EXPORT void wm_free(char *p) { free(p); }

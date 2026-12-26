// Command companion-server runs the Audiobook Companion processing pipeline next to an
// Audiobookshelf server and serves companion data to the app.
package main

import (
	"context"
	"errors"
	"fmt"
	"log/slog"
	"net/http"
	"net/url"
	"os"
	"os/exec"
	"os/signal"
	"path/filepath"
	"sync"
	"syscall"
	"time"

	"companion/server/internal/abs"
	"companion/server/internal/api"
	"companion/server/internal/auth"
	"companion/server/internal/config"
	"companion/server/internal/extract"
	"companion/server/internal/gemini"
	"companion/server/internal/images"
	"companion/server/internal/logx"
	"companion/server/internal/media"
	"companion/server/internal/pipeline"
	"companion/server/internal/store"
	"companion/server/internal/transcribe"
)

func main() {
	if err := run(); err != nil {
		fmt.Fprintln(os.Stderr, "companion-server:", err)
		os.Exit(1)
	}
}

func run() error {
	cfg, err := config.FromEnv()
	if err != nil {
		return fmt.Errorf("configuration:\n%w", err)
	}
	level := slog.LevelInfo
	if os.Getenv("COMPANION_DEBUG") == "1" {
		level = slog.LevelDebug
	}
	log := logx.New(os.Stderr, level, cfg.ABSAPIKey, cfg.GeminiAPIKey)
	slog.SetDefault(log)

	ffmpegPath, err := exec.LookPath("ffmpeg")
	if err != nil {
		return errors.New("ffmpeg not found on PATH")
	}
	if err := os.MkdirAll(cfg.DataDir, 0o755); err != nil {
		return fmt.Errorf("data dir: %w", err)
	}

	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	st, err := store.Open(ctx, filepath.Join(cfg.DataDir, "companion.db"))
	if err != nil {
		return fmt.Errorf("database: %w", err)
	}
	defer st.Close()

	absURL, err := url.Parse(cfg.ABSURL)
	if err != nil {
		return fmt.Errorf("COMPANION_ABS_URL: %w", err)
	}
	absClient := abs.New(cfg.ABSURL, cfg.ABSAPIKey)
	gem := gemini.New(cfg.GeminiAPIKey)
	ff := media.FFmpeg{Path: ffmpegPath}

	var tr transcribe.Transcriber
	switch cfg.Transcriber {
	case config.TranscriberGemini:
		tr = transcribe.NewGemini(gem, ff)
	default:
		tr = transcribe.NewWhisperServer(cfg.WhisperURL, ff)
	}

	steps := &pipeline.RealSteps{
		Store:       st,
		ABS:         absClient,
		Transcriber: tr,
		Extractor:   extract.New(st, gem.WithModel(gemini.ExtractModel, gemini.ExtractThinking)),
		Imager:      images.New(st, absClient, gem, cfg.DataDir, cfg.ImageDryRun, log),
		DataDir:     cfg.DataDir,
	}
	pipe := pipeline.New(pipeline.Options{
		Store: st, Steps: steps, Items: absClient, HasGeminiKey: cfg.GeminiConfigured(),
		ImagesEnabled: cfg.Images, DataDir: cfg.DataDir, Log: log,
	})
	if err := pipe.Boot(ctx); err != nil {
		return fmt.Errorf("pipeline boot: %w", err)
	}

	srv := &http.Server{
		Addr: cfg.Listen,
		Handler: (&api.Server{
			Store: st, Pipeline: pipe, Auth: auth.New(absClient, log), ABSURL: absURL, DataDir: cfg.DataDir,
			Transcriber: cfg.Transcriber, GeminiConfigured: cfg.GeminiConfigured(), Log: log,
		}).Handler(),
		ReadHeaderTimeout: 10 * time.Second,
		IdleTimeout:       2 * time.Minute,
		ErrorLog:          slog.NewLogLogger(log.Handler(), slog.LevelWarn),
	}

	var wg sync.WaitGroup
	wg.Add(1)
	go func() {
		defer wg.Done()
		pipe.Run(ctx)
	}()

	errc := make(chan error, 1)
	go func() {
		log.Info("listening", "addr", cfg.Listen, "transcriber", cfg.Transcriber,
			"gemini", cfg.GeminiConfigured(), "images", cfg.Images, "imageDryRun", cfg.ImageDryRun,
			"textModel", gemini.Model, "extractModel", gemini.ExtractModel, "imageModel", gemini.ImageModel)
		if err := srv.ListenAndServe(); !errors.Is(err, http.ErrServerClosed) {
			errc <- err
		}
		close(errc)
	}()

	select {
	case err := <-errc:
		stop()
		wg.Wait()
		return err
	case <-ctx.Done():
	}
	log.Info("shutting down")
	shutCtx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
	defer cancel()
	srvErr := srv.Shutdown(shutCtx)
	wg.Wait() // the running job is cancelled and re-queued as pending
	return srvErr
}

// Package config reads the server configuration from the environment and
// fails fast on anything missing or malformed.
package config

import (
	"errors"
	"fmt"
	"net/url"
	"os"
	"strconv"
	"strings"
)

const (
	TranscriberWhisper = "whisper"
	TranscriberGemini  = "gemini"
)

type Config struct {
	Listen       string
	DataDir      string
	ABSURL       string
	ABSAPIKey    string
	GeminiAPIKey string
	Transcriber  string
	WhisperURL   string
	ImageDryRun  bool
	Images       bool
}

// GeminiConfigured reports whether a Gemini key is available (extraction and
// image jobs park in waitingKey otherwise).
func (c Config) GeminiConfigured() bool { return c.GeminiAPIKey != "" }

// Load reads the configuration via getenv (os.Getenv in production) and
// readFile (os.ReadFile) for the `<NAME>_FILE` secret variants.
func Load(getenv func(string) string, readFile func(string) ([]byte, error)) (Config, error) {
	var errs []error
	c := Config{
		Listen:      orDefault(getenv("DIORAMA_LISTEN"), ":8484"),
		DataDir:     orDefault(getenv("DIORAMA_DATA_DIR"), "./data"),
		Transcriber: orDefault(strings.ToLower(strings.TrimSpace(getenv("DIORAMA_TRANSCRIBER"))), TranscriberWhisper),
		WhisperURL:  strings.TrimRight(strings.TrimSpace(getenv("DIORAMA_WHISPER_URL")), "/"),
	}

	absURL, err := NormalizeURL(getenv("DIORAMA_ABS_URL"))
	if err != nil {
		errs = append(errs, fmt.Errorf("DIORAMA_ABS_URL: %w", err))
	}
	c.ABSURL = absURL

	if c.ABSAPIKey, err = secret("DIORAMA_ABS_API_KEY", getenv, readFile); err != nil {
		errs = append(errs, err)
	} else if c.ABSAPIKey == "" {
		errs = append(errs, errors.New("DIORAMA_ABS_API_KEY (or DIORAMA_ABS_API_KEY_FILE) is required"))
	}
	if c.GeminiAPIKey, err = secret("DIORAMA_GEMINI_API_KEY", getenv, readFile); err != nil {
		errs = append(errs, err)
	}

	if c.ImageDryRun, err = boolEnv(getenv, "DIORAMA_IMAGE_DRY_RUN", false); err != nil {
		errs = append(errs, err)
	}
	if c.Images, err = boolEnv(getenv, "DIORAMA_IMAGES", true); err != nil {
		errs = append(errs, err)
	}

	switch c.Transcriber {
	case TranscriberWhisper:
		if c.WhisperURL == "" {
			errs = append(errs, errors.New("DIORAMA_WHISPER_URL is required when DIORAMA_TRANSCRIBER=whisper"))
		} else if _, err := NormalizeURL(c.WhisperURL); err != nil {
			errs = append(errs, fmt.Errorf("DIORAMA_WHISPER_URL: %w", err))
		}
	case TranscriberGemini:
		if c.GeminiAPIKey == "" {
			errs = append(errs, errors.New("DIORAMA_TRANSCRIBER=gemini requires DIORAMA_GEMINI_API_KEY"))
		}
	default:
		errs = append(errs, fmt.Errorf("DIORAMA_TRANSCRIBER must be %q or %q", TranscriberWhisper, TranscriberGemini))
	}
	return c, errors.Join(errs...)
}

// NormalizeURL enforces the http/https allowlist, rejects embedded
// credentials and strips trailing slashes.
func NormalizeURL(raw string) (string, error) {
	raw = strings.TrimSpace(raw)
	if raw == "" {
		return "", errors.New("required")
	}
	u, err := url.Parse(raw)
	if err != nil || (u.Scheme != "http" && u.Scheme != "https") || u.Host == "" {
		return "", errors.New("use an http:// or https:// address")
	}
	if u.User != nil {
		return "", errors.New("remove credentials from the URL")
	}
	return strings.TrimRight(raw, "/"), nil
}

func secret(name string, getenv func(string) string, readFile func(string) ([]byte, error)) (string, error) {
	direct := strings.TrimSpace(getenv(name))
	path := strings.TrimSpace(getenv(name + "_FILE"))
	if direct != "" && path != "" {
		return "", fmt.Errorf("set only one of %s and %s_FILE", name, name)
	}
	if path == "" {
		return direct, nil
	}
	b, err := readFile(path)
	if err != nil {
		// The path is not secret; the content is never echoed.
		return "", fmt.Errorf("%s_FILE: cannot read %s", name, path)
	}
	return strings.TrimSpace(string(b)), nil
}

func boolEnv(getenv func(string) string, name string, def bool) (bool, error) {
	v := strings.TrimSpace(getenv(name))
	if v == "" {
		return def, nil
	}
	b, err := strconv.ParseBool(v)
	if err != nil {
		return def, fmt.Errorf("%s: not a boolean (%q)", name, v)
	}
	return b, nil
}

func orDefault(v, def string) string {
	if strings.TrimSpace(v) == "" {
		return def
	}
	return strings.TrimSpace(v)
}

// FromEnv loads from the process environment.
func FromEnv() (Config, error) { return Load(os.Getenv, os.ReadFile) }

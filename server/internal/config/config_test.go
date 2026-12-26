package config

import (
	"errors"
	"strings"
	"testing"
)

func load(env map[string]string, files map[string]string) (Config, error) {
	return Load(func(k string) string { return env[k] }, func(p string) ([]byte, error) {
		if v, ok := files[p]; ok {
			return []byte(v), nil
		}
		return nil, errors.New("missing")
	})
}

func TestLoad(t *testing.T) {
	c, err := load(map[string]string{
		"COMPANION_ABS_URL":             "https://abs.example.com/",
		"COMPANION_ABS_API_KEY_FILE":    "/run/secrets/abs",
		"COMPANION_GEMINI_API_KEY_FILE": "/run/secrets/gemini",
		"COMPANION_WHISPER_URL":         "http://whisper:8080",
	}, map[string]string{"/run/secrets/abs": "abskey\n", "/run/secrets/gemini": " gkey "})
	if err != nil {
		t.Fatal(err)
	}
	if c.ABSURL != "https://abs.example.com" || c.ABSAPIKey != "abskey" || c.GeminiAPIKey != "gkey" ||
		c.Listen != ":8484" || c.Transcriber != TranscriberWhisper || !c.Images || c.ImageDryRun {
		t.Fatalf("%+v", c)
	}
}

func TestLoadFailsFast(t *testing.T) {
	cases := map[string]map[string]string{
		"missing abs":        {"COMPANION_WHISPER_URL": "http://w"},
		"creds in url":       {"COMPANION_ABS_URL": "https://u:p@abs", "COMPANION_ABS_API_KEY": "k", "COMPANION_WHISPER_URL": "http://w"},
		"whisper url needed": {"COMPANION_ABS_URL": "https://abs", "COMPANION_ABS_API_KEY": "k"},
		"gemini needs key":   {"COMPANION_ABS_URL": "https://abs", "COMPANION_ABS_API_KEY": "k", "COMPANION_TRANSCRIBER": "gemini"},
		"both key forms":     {"COMPANION_ABS_URL": "https://abs", "COMPANION_ABS_API_KEY": "k", "COMPANION_ABS_API_KEY_FILE": "/x", "COMPANION_WHISPER_URL": "http://w"},
		"bad bool":           {"COMPANION_ABS_URL": "https://abs", "COMPANION_ABS_API_KEY": "k", "COMPANION_WHISPER_URL": "http://w", "COMPANION_IMAGES": "maybe"},
	}
	for name, env := range cases {
		if _, err := load(env, nil); err == nil {
			t.Errorf("%s: expected an error", name)
		} else if strings.Contains(err.Error(), "k\"") {
			t.Errorf("%s: error echoes a secret: %v", name, err)
		}
	}
}

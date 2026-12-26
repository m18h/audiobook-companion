package gemini

import (
	"context"
	"encoding/base64"
	"encoding/json"
	"io"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

func b64(s string) string { return base64.StdEncoding.EncodeToString([]byte(s)) }

func TestParseImageResponseSkipsThoughtDrafts(t *testing.T) {
	body := `{"candidates":[{"content":{"parts":[
	  {"text":"planning"},
	  {"thought":true,"inlineData":{"mimeType":"image/png","data":"` + b64("draft1") + `"}},
	  {"inlineData":{"mimeType":"image/jpeg","data":"` + b64("final") + `"}},
	  {"thought":true,"inlineData":{"mimeType":"image/png","data":"` + b64("draft2") + `"}}
	]},"finishReason":"STOP"}]}`
	img, err := ParseImageResponse([]byte(body))
	if err != nil {
		t.Fatal(err)
	}
	if string(img.Bytes) != "final" || img.MimeType != "image/jpeg" {
		t.Fatalf("got %q %s", img.Bytes, img.MimeType)
	}
}

func TestParseImageResponseSnakeCaseAndDefaultMime(t *testing.T) {
	img, err := ParseImageResponse([]byte(`{"candidates":[{"content":{"parts":[{"inline_data":{"data":"` + b64("x") + `"}}]}}]}`))
	if err != nil || string(img.Bytes) != "x" || img.MimeType != "image/png" {
		t.Fatalf("got %+v %v", img, err)
	}
}

func TestParseImageResponseRefusals(t *testing.T) {
	cases := []struct {
		body       string
		safety     bool
		msgContain string
	}{
		{`{"promptFeedback":{"blockReason":"PROHIBITED_CONTENT"}}`, true, "PROHIBITED_CONTENT"},
		{`{"candidates":[{"content":{"parts":[]},"finishReason":"IMAGE_SAFETY"}]}`, true, "IMAGE_SAFETY"},
		{`{"candidates":[{"content":{"parts":[]},"finishReason":"RECITATION"}]}`, true, "RECITATION"},
		{`{"candidates":[{"content":{"parts":[{"text":"I can't draw that."}]},"finishReason":"STOP"}]}`, true, "can't draw"},
		{`{"candidates":[{"content":{"parts":[]},"finishReason":"MAX_TOKENS"}]}`, false, "MAX_TOKENS"},
	}
	for _, c := range cases {
		_, err := ParseImageResponse([]byte(c.body))
		ge, ok := AsError(err)
		if !ok || ge.Safety != c.safety || ge.Terminal() != c.safety || !strings.Contains(ge.Msg, c.msgContain) {
			t.Errorf("%s → %+v", c.body, err)
		}
	}
}

func TestParseTextResponse(t *testing.T) {
	txt, err := ParseTextResponse([]byte(`{"candidates":[{"content":{"parts":[{"text":"secret plan","thought":true},{"text":"{\"a\":"},{"text":"1}"}]}}]}`))
	if err != nil || txt != `{"a":1}` {
		t.Fatalf("got %q %v", txt, err)
	}
	if _, err := ParseTextResponse([]byte(`{"candidates":[]}`)); err == nil {
		t.Fatal("empty candidates must fail")
	}
}

func TestClassifyHTTPError(t *testing.T) {
	msg := func(m string) []byte { return []byte(`{"error":{"message":"` + m + `"}}`) }
	cases := []struct {
		code int
		body []byte
		chk  func(*Error) bool
	}{
		{401, msg("bad"), func(e *Error) bool { return e.Auth }},
		{403, msg("denied"), func(e *Error) bool { return e.Auth }},
		{400, msg("API key not valid. Please pass a valid API key."), func(e *Error) bool { return e.Auth }},
		{400, msg("Invalid argument"), func(e *Error) bool { return !e.Auth && !e.Rate && !e.Terminal() }},
		{429, msg("Resource exhausted"), func(e *Error) bool { return e.Rate && !e.Terminal() }},
		{503, msg("The model is overloaded"), func(e *Error) bool { return e.Rate }},
		{429, msg("Quota exceeded for metric: generate_content_free_tier_requests, limit: 0, model: x"),
			func(e *Error) bool { return e.Billing && e.Terminal() && !e.Rate }},
		// The real message: the limit comes after 300+ characters.
		{429, msg("You exceeded your current quota, please check your plan and billing details. For more information on this error, head to: https://aistudio.google.com/docs/rate-limits. To monitor your current usage, head to: https://aistudio.google.com/rate-limit. " +
			"* Quota exceeded for metric: generativelanguage.googleapis.com/generate_content_free_tier_requests, limit: 0, model: gemini-nano-banana-2.1"),
			func(e *Error) bool { return e.Billing && !e.Rate }},
		{404, msg("models/x is not found"), func(e *Error) bool { return e.NotFound && !e.Terminal() }},
		{500, []byte("oops"), func(e *Error) bool { return !e.Rate && !e.Auth && strings.Contains(e.Msg, "oops") }},
	}
	for _, c := range cases {
		if e := ClassifyHTTPError(c.code, c.body); !c.chk(e) {
			t.Errorf("%d %s → %+v", c.code, c.body, e)
		}
	}
}

func TestKeyTravelsInHeaderOnly(t *testing.T) {
	var gotKey, gotQuery, gotPath string
	var gotBody map[string]any
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		gotKey, gotQuery, gotPath = r.Header.Get("x-goog-api-key"), r.URL.RawQuery, r.URL.Path
		b, _ := io.ReadAll(r.Body)
		json.Unmarshal(b, &gotBody)
		io.WriteString(w, `{"candidates":[{"content":{"parts":[{"text":"{\"ok\":true}"}]}}]}`)
	}))
	defer srv.Close()

	raw, err := New("AIzaTESTKEY").WithBase(srv.URL).GenerateJSON(context.Background(), "hi", map[string]any{"type": "OBJECT"})
	if err != nil || string(raw) != `{"ok":true}` {
		t.Fatalf("got %s %v", raw, err)
	}
	if gotKey != "AIzaTESTKEY" || gotQuery != "" || strings.Contains(gotPath, "AIza") {
		t.Fatalf("key=%q query=%q path=%q", gotKey, gotQuery, gotPath)
	}
	if gotPath != "/models/"+Model+":generateContent" {
		t.Fatalf("path %s", gotPath)
	}
	gc := gotBody["generationConfig"].(map[string]any)
	if gc["responseMimeType"] != "application/json" || gc["responseSchema"] == nil {
		t.Fatalf("generationConfig %v", gc)
	}
}

func TestInvalidJSONAndMissingKey(t *testing.T) {
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		io.WriteString(w, `{"candidates":[{"content":{"parts":[{"text":"not json"}]}}]}`)
	}))
	defer srv.Close()
	if _, err := New("k").WithBase(srv.URL).GenerateJSON(context.Background(), "p", nil); err == nil {
		t.Fatal("invalid JSON must fail")
	}
	_, err := New("").GenerateJSON(context.Background(), "p", nil)
	if ge, ok := AsError(err); !ok || !ge.Auth {
		t.Fatalf("missing key → %v", err)
	}
}

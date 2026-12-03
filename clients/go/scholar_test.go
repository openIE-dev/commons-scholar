package scholar

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"os"
	"testing"
)

func TestClientEndpointsAndProtocols(t *testing.T) {
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		var body map[string]any
		if r.Method == http.MethodPost {
			_ = json.NewDecoder(r.Body).Decode(&body)
		}
		w.Header().Set("Content-Type", "application/json")
		_ = json.NewEncoder(w).Encode(map[string]any{
			"method": r.Method,
			"path":   r.URL.RequestURI(),
			"body":   body,
		})
	}))
	defer srv.Close()

	c := NewClient(srv.URL)
	ctx := context.Background()

	askRes, err := c.Ask(ctx, "Landauer", 4)
	if err != nil || askRes["path"] != "/api/ask?q=Landauer&top=4" {
		t.Fatalf("Ask failed: %v %v", err, askRes)
	}

	chatRes, err := c.ChatCompletions(ctx, "", "Check SI")
	if err != nil || chatRes["path"] != "/v1/chat/completions" {
		t.Fatalf("ChatCompletions failed: %v %v", err, chatRes)
	}

	a2aRes, err := c.A2ASend(ctx, "Verify C2PA", "commons_ask")
	if err != nil || a2aRes["path"] != "/a2a" {
		t.Fatalf("A2ASend failed: %v %v", err, a2aRes)
	}

	acpRes, err := c.ACPRun(ctx, "Run cospan")
	if err != nil || acpRes["path"] != "/acp/runs" {
		t.Fatalf("ACPRun failed: %v %v", err, acpRes)
	}

	refRes, err := c.Reference(ctx, "omni-video-align", "rram", nil)
	if err != nil || refRes["path"] != "/api/reference/omni-video-align?q=rram" {
		t.Fatalf("Reference failed: %v %v", err, refRes)
	}

	lbRes, err := c.ScholarBenchLeaderboard(ctx, "Landauer")
	if err != nil || lbRes["path"] != "/api/reference/scholar-bench?mode=leaderboard&q=Landauer" {
		t.Fatalf("ScholarBenchLeaderboard failed: %v %v", err, lbRes)
	}

	wlRes, err := c.WaldenLineage(ctx, "zenodo", nil)
	if err != nil || wlRes["path"] != "/api/reference/walden-lineage?q=zenodo" {
		t.Fatalf("WaldenLineage failed: %v %v", err, wlRes)
	}
}

func TestLiveEphemeralServerConformance(t *testing.T) {
	liveURL := os.Getenv("COMMONS_LIVE_URL")
	if liveURL == "" {
		return
	}
	c := NewClient(liveURL)
	ctx := context.Background()

	if _, err := c.Ask(ctx, "Landauer", 3); err != nil {
		t.Fatalf("live Ask failed: %v", err)
	}
	if _, err := c.ChatCompletions(ctx, "", "Landauer limit"); err != nil {
		t.Fatalf("live ChatCompletions failed: %v", err)
	}
	if _, err := c.A2ASend(ctx, "Audit Landauer", "commons_ask"); err != nil {
		t.Fatalf("live A2ASend failed: %v", err)
	}
	if _, err := c.ACPRun(ctx, "Check SI"); err != nil {
		t.Fatalf("live ACPRun failed: %v", err)
	}
	lb, err := c.ScholarBenchLeaderboard(ctx, "")
	if err != nil || lb["winner_model_id"] != "commons-scholar-v48-firewall" {
		t.Fatalf("live ScholarBenchLeaderboard failed: %v %v", err, lb)
	}
	wl, err := c.WaldenLineage(ctx, "", nil)
	if err != nil || wl["complete_triad_count"] == nil {
		t.Fatalf("live WaldenLineage failed: %v %v", err, wl)
	}
	reg, err := c.SdkRegistry(ctx)
	if err != nil || reg["sdk_version"] != "0.70.0" {
		t.Fatalf("live SdkRegistry failed: %v %v", err, reg)
	}
	ls, err := c.UcbLstar(ctx)
	if err != nil || ls["ucb_version"] != "2.1.0" {
		t.Fatalf("live UcbLstar failed: %v %v", err, ls)
	}
}

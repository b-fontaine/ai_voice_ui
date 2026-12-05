package openailive_test

import (
	"context"
	"net/http"
	"net/http/httptest"
	"strings"
	"sync/atomic"
	"testing"

	"github.com/b-fontaine/ai_voice_ui/backend/orchestrator/internal/adapter/openailive"
)

// productionOptions construit des options SANS l'exception HTTP réservée aux
// tests : c'est la configuration que reçoit la production.
func productionOptions(baseURL string) openailive.Options {
	return openailive.Options{
		APIKey:           testKey,
		BaseURL:          baseURL,
		Model:            "model-test",
		Voice:            "voice-test",
		DelegationType:   "client",
		Instructions:     "consignes de test",
		AppendAckTimeout: testOptions("").AppendAckTimeout,
	}
}

// TestProductionRefusesPlainHTTP garde la règle de production : une base
// http:// (même en bouclage) est refusée avant tout envoi, donc avant que la
// clé ne quitte le processus [ma-openai-go-v4-migration].
func TestProductionRefusesPlainHTTP(t *testing.T) {
	calls := []struct {
		name string
		call func(ctx context.Context, p *openailive.Provider) error
	}{
		{"CreateSession", func(ctx context.Context, p *openailive.Provider) error {
			_, err := p.CreateSession(ctx, "v=0 offer")
			return err
		}},
		{"Hangup", func(ctx context.Context, p *openailive.Provider) error {
			return p.Hangup(ctx, "live_abc")
		}},
		{"Sideband", func(ctx context.Context, p *openailive.Provider) error {
			sb, err := p.Sideband(ctx, "live_abc")
			if sb != nil {
				_ = sb.Close(ctx)
			}
			return err
		}},
	}
	for _, tc := range calls {
		t.Run(tc.name, func(t *testing.T) {
			var hits atomic.Int32
			srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
				hits.Add(1)
				w.WriteHeader(http.StatusTeapot)
			}))
			defer srv.Close()
			if !strings.HasPrefix(srv.URL, "http://127.0.0.1:") {
				t.Fatalf("base attendue en http://127.0.0.1:<port>, obtenue %q", srv.URL)
			}

			p, err := openailive.New(productionOptions(srv.URL))
			if err != nil {
				t.Fatal(err)
			}
			err = tc.call(ctxT(t), p)
			if err == nil {
				t.Fatal("erreur attendue pour une base http:// sans l'exception de test")
			}
			if n := hits.Load(); n != 0 {
				t.Fatalf("le faux serveur a reçu %d requête(s), 0 attendue", n)
			}
			if strings.Contains(err.Error(), testKey) {
				t.Fatalf("la clé apparaît dans l'erreur : %q", err.Error())
			}
		})
	}
}

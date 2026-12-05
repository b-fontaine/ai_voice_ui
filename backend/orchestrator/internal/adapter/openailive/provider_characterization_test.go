package openailive_test

// Tests de caractérisation (spec 023, T10) : ils figent, sous openai-go v3, le
// JSON réellement échangé avec l'API Live. Chaque corps ou trame est décodé en
// entier et comparé par reflect.DeepEqual à un littéral complet : une clé
// ajoutée, retirée ou modifiée par une montée de version du SDK les fait
// échouer. Ils doivent rester verts, sans retouche, après la montée en v4.

import (
	"encoding/json"
	"io"
	"net/http"
	"net/http/httptest"
	"reflect"
	"sync"
	"testing"

	"github.com/b-fontaine/ai_voice_ui/backend/orchestrator/internal/adapter/openailive"
	"github.com/b-fontaine/ai_voice_ui/backend/orchestrator/internal/port"
)

// minimalCreateResponse est la plus petite réponse de création acceptée.
const minimalCreateResponse = `{"session":{"id":"live_abc"},"transport":{"type":"webrtc","sdp":"v=0 answer"}}`

// recordedRequest est une requête HTTP reçue par le faux serveur.
type recordedRequest struct {
	method, path string
	body         []byte
}

// recordingServer enregistre chaque requête reçue et répond toujours status et
// response (JSON).
type recordingServer struct {
	*httptest.Server
	mu   sync.Mutex
	reqs []recordedRequest
}

func newRecordingServer(t *testing.T, status int, response string) *recordingServer {
	t.Helper()
	s := &recordingServer{}
	s.Server = httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		raw, _ := io.ReadAll(r.Body)
		s.mu.Lock()
		s.reqs = append(s.reqs, recordedRequest{method: r.Method, path: r.URL.Path, body: raw})
		s.mu.Unlock()
		if response != "" {
			w.Header().Set("Content-Type", "application/json")
		}
		w.WriteHeader(status)
		_, _ = io.WriteString(w, response)
	}))
	t.Cleanup(s.Close)
	return s
}

func (s *recordingServer) requests() []recordedRequest {
	s.mu.Lock()
	defer s.mu.Unlock()
	return append([]recordedRequest(nil), s.reqs...)
}

// onlyRequest renvoie l'unique requête reçue ; toute autre quantité échoue.
func (s *recordingServer) onlyRequest(t *testing.T) recordedRequest {
	t.Helper()
	reqs := s.requests()
	if len(reqs) != 1 {
		t.Fatalf("%d requêtes reçues, une seule attendue : %+v", len(reqs), reqs)
	}
	return reqs[0]
}

// decodeJSON décode raw en entier dans une valeur générique.
func decodeJSON(t *testing.T, raw []byte) any {
	t.Helper()
	var v any
	if err := json.Unmarshal(raw, &v); err != nil {
		t.Fatalf("JSON invalide %q : %v", raw, err)
	}
	return v
}

func assertDeepEqual(t *testing.T, what string, got, want any) {
	t.Helper()
	if !reflect.DeepEqual(got, want) {
		t.Fatalf("%s :\n reçu    %#v\n attendu %#v", what, got, want)
	}
}

// createSessionRequest crée une session avec o contre un serveur qui répond
// response, et renvoie la requête reçue et la session décodée par l'adaptateur.
func createSessionRequest(t *testing.T, o openailive.Options, response string) (recordedRequest, port.LiveSession) {
	t.Helper()
	srv := newRecordingServer(t, http.StatusOK, response)
	o.BaseURL = srv.URL
	p, err := openailive.New(o)
	if err != nil {
		t.Fatal(err)
	}
	got, err := p.CreateSession(ctxT(t), "v=0 offer")
	if err != nil {
		t.Fatal(err)
	}
	return srv.onlyRequest(t), got
}

// expectedCreateBody est le corps complet attendu de POST /live/sessions ;
// delegation est l'objet de délégation attendu.
func expectedCreateBody(model string, delegation map[string]any) map[string]any {
	return map[string]any{
		"session": map[string]any{
			"model":        model,
			"instructions": "consignes de test",
			"delegation":   delegation,
			"audio": map[string]any{
				"output": map[string]any{"voice": "voice-test"},
			},
		},
		"transport": map[string]any{"sdp": "v=0 offer", "type": "webrtc"},
	}
}

// (a) Corps complet de la création de session, pour les deux modèles et les
// trois formes de délégation (sans délai, délai non nul, délai nul).
func TestCharacterizeCreateSessionBody(t *testing.T) {
	ms := func(v int64) *int64 { return &v }
	for _, model := range []string{"gpt-live-1", "gpt-live-1.1"} {
		for _, tc := range []struct {
			name       string
			ackDelay   *int64
			delegation map[string]any
		}{
			{"sans délai", nil, map[string]any{"type": "client"}},
			{"délai 1500", ms(1500), map[string]any{"type": "client", "acknowledgement_delay_ms": float64(1500)}},
			{"délai 0", ms(0), map[string]any{"type": "client", "acknowledgement_delay_ms": float64(0)}},
		} {
			t.Run(model+"/"+tc.name, func(t *testing.T) {
				o := testOptions("")
				o.Model = model
				o.AcknowledgementDelayMs = tc.ackDelay
				req, _ := createSessionRequest(t, o, minimalCreateResponse)
				if req.method != http.MethodPost || req.path != "/live/sessions" {
					t.Fatalf("requête : %s %s", req.method, req.path)
				}
				assertDeepEqual(t, "corps de création", decodeJSON(t, req.body), any(expectedCreateBody(model, tc.delegation)))
			})
		}
	}
}

// Les instructions arrivent dans session.instructions octet pour octet : multiligne,
// accents, guillemets français, tiret long, apostrophe, markdown, caractères à échapper
// en JSON ou en HTML, tabulation, saut de ligne final.
func TestCharacterizeCreateSessionInstructionsVerbatim(t *testing.T) {
	o := testOptions("")
	o.Instructions = "# Rôle\n« Brise » — n'invente rien.\n- `code` <b>&\"\t\n"
	req, _ := createSessionRequest(t, o, minimalCreateResponse)
	var body struct {
		Session struct {
			Instructions *string `json:"instructions"`
		} `json:"session"`
	}
	if err := json.Unmarshal(req.body, &body); err != nil {
		t.Fatalf("corps de création illisible : %v", err)
	}
	if body.Session.Instructions == nil {
		t.Fatal("session.instructions absent du corps de création")
	}
	if got := *body.Session.Instructions; got != o.Instructions {
		t.Fatalf("session.instructions = %q, attendu %q", got, o.Instructions)
	}
}

// (e) Une réponse de création complète et réaliste (champs inconnus, nombres,
// objets imbriqués) est décodée : seuls l'ID et l'answer SDP sont retenus.
func TestCharacterizeCreateSessionDecodesFullResponse(t *testing.T) {
	const response = `{
	  "session": {
	    "id": "live_68a1f0c2e4b94d3c",
	    "object": "live.session",
	    "model": "gpt-live-1.1",
	    "created_at": 1796515200,
	    "expires_at": 1796518800,
	    "instructions": "consignes de test",
	    "audio": {"output": {"voice": "voice-test", "speed": 1.0, "sample_rate": 24000}},
	    "delegation": {"type": "client", "acknowledgement_delay_ms": 1500},
	    "usage": {"seconds": 0, "context_window": {"usage_ratio": 0.0, "tokens": 0}},
	    "future_field": [1, 2.5, null, true, {"nested": "x"}]
	  },
	  "transport": {
	    "type": "webrtc",
	    "sdp": "v=0\r\no=- 4611731400430051336 2 IN IP4 127.0.0.1\r\ns=-\r\nt=0 0\r\n",
	    "ice_servers": [{"urls": ["stun:stun.example.invalid:3478"]}]
	  },
	  "request_id": "req_0123456789",
	  "latency_ms": 42.5
	}`
	_, got := createSessionRequest(t, testOptions(""), response)
	assertDeepEqual(t, "session décodée", got, port.LiveSession{
		ID:        "live_68a1f0c2e4b94d3c",
		AnswerSDP: "v=0\r\no=- 4611731400430051336 2 IN IP4 127.0.0.1\r\ns=-\r\nt=0 0\r\n",
	})
}

// (b) Raccrochage : POST sur le bon chemin, corps vide (le SDK n'en envoie pas).
func TestCharacterizeHangupRequest(t *testing.T) {
	srv := newRecordingServer(t, http.StatusNoContent, "")
	p, err := openailive.New(testOptions(srv.URL))
	if err != nil {
		t.Fatal(err)
	}
	if err := p.Hangup(ctxT(t), "live_abc"); err != nil {
		t.Fatalf("Hangup: %v", err)
	}
	req := srv.onlyRequest(t)
	assertDeepEqual(t, "requête de raccrochage", req, recordedRequest{
		method: http.MethodPost,
		path:   "/live/sessions/live_abc/hangup",
		body:   []byte{},
	})
}

// (c) Attache du sideband : une seule requête (la poignée de main WebSocket),
// sur /live/sessions/{id}/attach, y compris après la fermeture.
func TestCharacterizeSidebandAttach(t *testing.T) {
	srv := newSidebandServer(t, nil, false, true)
	p, err := openailive.New(testOptions(srv.URL))
	if err != nil {
		t.Fatal(err)
	}
	sb, err := p.Sideband(ctxT(t), "live_abc")
	if err != nil {
		t.Fatal(err)
	}
	if err := sb.Close(ctxT(t)); err != nil {
		t.Fatal(err)
	}
	srv.mu.Lock()
	defer srv.mu.Unlock()
	if srv.hits != 1 || srv.method != http.MethodGet || srv.path != "/live/sessions/live_abc/attach" {
		t.Fatalf("attache : %d requête(s), dernière %s %s", srv.hits, srv.method, srv.path)
	}
}

// replyToAll acquitte les commentaires et les consignes, et répond
// session.closed à session.close.
func replyToAll(cmd map[string]any) []string {
	switch cmd["type"] {
	case "session.instructions.append":
		return ackInstructionsFor(cmd)
	case "session.close":
		return []string{`{"type":"session.closed","event_id":"e","reason":"close_requested"}`}
	}
	return ackFor(cmd)
}

// (d) Trames sortantes du sideband, décodées en entier, dans l'ordre d'envoi.
func TestCharacterizeSidebandOutgoingFrames(t *testing.T) {
	srv := newReactiveServer(t, nil, replyToAll)
	p, err := openailive.New(testOptions(srv.URL))
	if err != nil {
		t.Fatal(err)
	}
	sb, err := p.Sideband(ctxT(t), "live_abc")
	if err != nil {
		t.Fatal(err)
	}
	if err := sb.AppendCommentary(ctxT(t), "dlg_1", "Je regarde, un instant."); err != nil {
		t.Fatalf("AppendCommentary: %v", err)
	}
	if err := sb.AppendGeneralCommentary(ctxT(t), "La release 3.4 est bloquée."); err != nil {
		t.Fatalf("AppendGeneralCommentary: %v", err)
	}
	if err := sb.AppendInstructions(ctxT(t), "Confirme brièvement la décision."); err != nil {
		t.Fatalf("AppendInstructions: %v", err)
	}
	if err := sb.Close(ctxT(t)); err != nil {
		t.Fatalf("Close: %v", err)
	}
	assertDeepEqual(t, "trames sortantes", srv.commands(), []map[string]any{
		{
			"type":          "session.commentary.append",
			"event_id":      "gc-dlg_1-1",
			"delegation_id": "dlg_1",
			"content":       "Je regarde, un instant.",
		},
		{
			"type":          "session.commentary.append",
			"event_id":      "gc-general-2",
			"delegation_id": nil,
			"content":       "La release 3.4 est bloquée.",
		},
		{
			"type":          "session.instructions.append",
			"event_id":      "gi-general-3",
			"delegation_id": nil,
			"content":       "Confirme brièvement la décision.",
		},
		{
			"type":     "session.close",
			"event_id": "orchestrator-close",
		},
	})
}

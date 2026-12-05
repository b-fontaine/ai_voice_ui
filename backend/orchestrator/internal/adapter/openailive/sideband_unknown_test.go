package openailive_test

import (
	"context"
	"errors"
	"fmt"
	"log/slog"
	"strings"
	"testing"
	"time"

	"github.com/b-fontaine/ai_voice_ui/backend/orchestrator/internal/adapter/openailive"
	"github.com/b-fontaine/ai_voice_ui/backend/orchestrator/internal/port"
)

const unknownMsg = "événement sideband inconnu ignoré"

// runFrames rejoue frames (terminées par session.closed) avec un journal au
// niveau de production (Info, comme cmd/orchestrator/main.go) et attend la fin
// du flux : toutes les trames ont alors été lues.
func runFrames(t *testing.T, frames []string) string {
	t.Helper()
	srv := newSidebandServer(t, frames, false, false)
	buf := &lockedBuf{}
	opts := testOptions(srv.URL)
	opts.Logger = slog.New(slog.NewTextHandler(buf, nil))
	sb := openSideband(t, opts)
	for {
		e := nextEvent(t, sb.Events())
		if e.Type == port.EventClosed {
			break
		}
	}
	expectClosedChannel(t, sb.Events())
	return buf.String()
}

// unknownLines renvoie les lignes du journal signalant un type inconnu.
func unknownLines(out string) []string {
	var lines []string
	for _, l := range strings.Split(out, "\n") {
		if strings.Contains(l, unknownMsg) {
			lines = append(lines, l)
		}
	}
	return lines
}

// Un type inconnu est journalisé une seule fois par session, sans la charge
// utile de la trame (revue P6 de 023). Niveau Info (revue R1 de 023) : la ligne
// doit être visible avec le journal de production, réglé au niveau Info.
func TestUnknownSidebandTypeLoggedOnceWithoutPayload(t *testing.T) {
	out := runFrames(t, []string{
		`{"type":"session.unknown_x","secret_payload":"NE-PAS-JOURNALISER"}`,
		`{"type":"session.unknown_x","secret_payload":"NE-PAS-JOURNALISER"}`,
		`{"type":"session.closed","event_id":"c","reason":"expired"}`,
	})
	lines := unknownLines(out)
	if len(lines) != 1 {
		t.Fatalf("une ligne « inconnu » attendue, journal = %q", out)
	}
	if !strings.Contains(lines[0], "level=INFO") || !strings.Contains(lines[0], "type=session.unknown_x") {
		t.Fatalf("ligne Info portant le type attendue : %q", lines[0])
	}
	if strings.Contains(out, "NE-PAS-JOURNALISER") {
		t.Fatalf("la charge utile ne doit jamais être journalisée : %q", out)
	}
}

// Les types traités ou volontairement ignorés ne sont pas signalés, même
// quand leur contenu est écarté (base64 invalide, délégation sans id,
// acquittement non corrélé, error non corrélée).
func TestKnownSidebandTypesNotLoggedAsUnknown(t *testing.T) {
	out := runFrames(t, []string{
		`{"type":"session.input_transcript.delta","event_id":"1","delta":"a"}`,
		`{"type":"session.output_transcript.delta","event_id":"2","delta":"b"}`,
		`{"type":"session.output_audio.delta","event_id":"3","delta":"!!pas-du-base64!!"}`,
		`{"type":"session.usage.updated","event_id":"4","usage":{"seconds":1}}`,
		`{"type":"session.delegation.created","event_id":"5","delegation":{"id":""}}`,
		`{"type":"session.commentary.appended","event_id":"6"}`,
		`{"type":"session.instructions.appended","event_id":"7"}`,
		`{"type":"error","event_id":"8","error":{"message":"m"}}`,
		`{"type":"session.input_audio.append","event_id":"9","audio":"AAAA"}`,
		`{"type":"session.closed","event_id":"c","reason":"expired"}`,
	})
	if lines := unknownLines(out); len(lines) != 0 {
		t.Fatalf("aucun type connu ne doit être signalé, journal = %q", out)
	}
}

// Un type très long est tronqué dans le journal.
func TestUnknownSidebandTypeTruncated(t *testing.T) {
	long := "session." + strings.Repeat("x", 500)
	out := runFrames(t, []string{
		`{"type":"` + long + `"}`,
		`{"type":"session.closed","event_id":"c","reason":"expired"}`,
	})
	lines := unknownLines(out)
	if len(lines) != 1 {
		t.Fatalf("une ligne « inconnu » attendue, journal = %q", out)
	}
	want := "type=" + long[:openailive.MaxLoggedTypeBytes] + " "
	if !strings.Contains(lines[0]+" ", want) || strings.Contains(lines[0], long[:openailive.MaxLoggedTypeBytes+1]) {
		t.Fatalf("type tronqué à %d octets attendu : %q", openailive.MaxLoggedTypeBytes, lines[0])
	}
}

// L'ensemble des types vus est borné : au-delà, plus de nouvelle ligne.
func TestUnknownSidebandTypesBounded(t *testing.T) {
	var frames []string
	for i := range openailive.MaxUnknownTypes + 8 {
		frames = append(frames, fmt.Sprintf(`{"type":"session.unknown_%d"}`, i))
	}
	frames = append(frames, `{"type":"session.closed","event_id":"c","reason":"expired"}`)
	out := runFrames(t, frames)
	if n := len(unknownLines(out)); n != openailive.MaxUnknownTypes {
		t.Fatalf("%d lignes, %d attendues au plus", n, openailive.MaxUnknownTypes)
	}
}

// Une trame illisible ou sans type ne vide jamais sa charge utile dans le journal.
func TestUnreadableSidebandFrameNotDumped(t *testing.T) {
	out := runFrames(t, []string{
		`{"secret_payload":"NE-PAS-JOURNALISER"}`,
		`{"type":42,"secret_payload":"NE-PAS-JOURNALISER"}`,
		`pas-du-json NE-PAS-JOURNALISER`,
		`{"type":"session.closed","event_id":"c","reason":"expired"}`,
	})
	if strings.Contains(out, "NE-PAS-JOURNALISER") {
		t.Fatalf("la charge utile ne doit jamais être journalisée : %q", out)
	}
}

const uncorrelatedMsg = "erreur sideband non rattachée à une commande"

// uncorrelatedLines renvoie les lignes du journal signalant une erreur sideband
// non rattachée à une commande en attente.
func uncorrelatedLines(out string) []string {
	var lines []string
	for _, l := range strings.Split(out, "\n") {
		if strings.Contains(l, uncorrelatedMsg) {
			lines = append(lines, l)
		}
	}
	return lines
}

// Une trame error sans client_event_id laisse une ligne Warn portant son code
// et son type, jamais son message (revue R2 de 023).
func TestUncorrelatedSidebandErrorLoggedWithoutMessage(t *testing.T) {
	out := runFrames(t, []string{
		`{"type":"error","event_id":"e","error":{"code":"x_code","type":"invalid_request_error","message":"NE-PAS-JOURNALISER"}}`,
		`{"type":"session.closed","event_id":"c","reason":"expired"}`,
	})
	lines := uncorrelatedLines(out)
	if len(lines) != 1 {
		t.Fatalf("une ligne « non rattachée » attendue, journal = %q", out)
	}
	for _, want := range []string{"level=WARN", "code=x_code", "type=invalid_request_error"} {
		if !strings.Contains(lines[0], want) {
			t.Fatalf("%q attendu dans %q", want, lines[0])
		}
	}
	if strings.Contains(out, "NE-PAS-JOURNALISER") {
		t.Fatalf("le message d'erreur ne doit jamais être journalisé : %q", out)
	}
	if l := unknownLines(out); len(l) != 0 {
		t.Fatalf("une trame error n'est pas un type inconnu : %q", out)
	}
}

// Une erreur corrélée qui arrive après l'expiration du délai d'acquittement
// (commande plus en attente) laisse aussi une ligne Warn sans message.
func TestLateCorrelatedSidebandErrorLoggedWithoutMessage(t *testing.T) {
	srv := newReactiveServer(t, nil, func(cmd map[string]any) []string {
		if cmd["type"] != "session.commentary.append" {
			return nil // session.close reste sans réponse
		}
		id, _ := cmd["event_id"].(string)
		time.Sleep(300 * time.Millisecond) // au-delà de AppendAckTimeout
		return []string{`{"type":"error","event_id":"srv","client_event_id":"` + id +
			`","error":{"type":"invalid_request_error","code":"late_code","message":"NE-PAS-JOURNALISER"}}`}
	})
	buf := &lockedBuf{}
	opts := testOptions(srv.URL)
	opts.AppendAckTimeout = 100 * time.Millisecond
	opts.Logger = slog.New(slog.NewTextHandler(buf, nil))
	sb := openSideband(t, opts)
	if err := sb.AppendCommentary(ctxT(t), "dlg_1", "texte"); !errors.Is(err, port.ErrVoiceNoAck) {
		t.Fatalf("ErrVoiceNoAck attendue, reçu %v", err)
	}
	deadline := time.Now().Add(3 * time.Second)
	for len(uncorrelatedLines(buf.String())) == 0 && time.Now().Before(deadline) {
		time.Sleep(10 * time.Millisecond)
	}
	out := buf.String()
	lines := uncorrelatedLines(out)
	if len(lines) != 1 {
		t.Fatalf("une ligne « non rattachée » attendue, journal = %q", out)
	}
	for _, want := range []string{"level=WARN", "code=late_code", "type=invalid_request_error"} {
		if !strings.Contains(lines[0], want) {
			t.Fatalf("%q attendu dans %q", want, lines[0])
		}
	}
	if strings.Contains(out, "NE-PAS-JOURNALISER") {
		t.Fatalf("le message d'erreur ne doit jamais être journalisé : %q", out)
	}
}

// Une erreur corrélée à une commande en attente est rendue à l'appelant et ne
// produit pas la ligne « non rattachée ».
func TestCorrelatedSidebandErrorNotLoggedAsUncorrelated(t *testing.T) {
	srv := newReactiveServer(t, nil, func(cmd map[string]any) []string {
		if cmd["type"] != "session.commentary.append" {
			return nil // session.close reste sans réponse
		}
		id, _ := cmd["event_id"].(string)
		return []string{`{"type":"error","event_id":"srv","client_event_id":"` + id +
			`","error":{"type":"invalid_request_error","code":"bad","message":"m"}}`}
	})
	buf := &lockedBuf{}
	opts := testOptions(srv.URL)
	opts.AppendAckTimeout = 3 * time.Second
	opts.Logger = slog.New(slog.NewTextHandler(buf, nil))
	sb := openSideband(t, opts)
	if err := sb.AppendCommentary(ctxT(t), "dlg_1", "texte"); !errors.Is(err, port.ErrVoiceRefused) {
		t.Fatalf("ErrVoiceRefused attendue, reçu %v", err)
	}
	// Close attend la fin de la boucle de lecture : la trame error a été traitée.
	ctx, cancel := context.WithTimeout(context.Background(), 200*time.Millisecond)
	defer cancel()
	_ = sb.Close(ctx)
	if out := buf.String(); len(uncorrelatedLines(out)) != 0 {
		t.Fatalf("aucune ligne « non rattachée » attendue, journal = %q", out)
	}
}

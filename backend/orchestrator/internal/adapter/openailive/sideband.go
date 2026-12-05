package openailive

import (
	"context"
	"encoding/base64"
	"encoding/json"
	"errors"
	"fmt"
	"log/slog"
	"strings"
	"sync"
	"sync/atomic"
	"time"
	"unicode/utf8"

	"github.com/openai/openai-go/v4/live"
	"github.com/openai/openai-go/v4/packages/param"

	"github.com/b-fontaine/ai_voice_ui/backend/orchestrator/internal/port"
)

const eventBuffer = 64

// Bornes du journal des types sideband inconnus (revue P6 de 023).
const (
	maxUnknownTypes    = 32 // types distincts journalisés par session, au plus
	maxLoggedTypeBytes = 64 // longueur maximale d'un type journalisé
)

// sideband traduit les événements du fournisseur en port.LiveEvent.
type sideband struct {
	conn   *live.SidebandConnection
	p      *Provider
	events chan port.LiveEvent
	done   chan struct{} // fermé quand la boucle de lecture est terminée
	cancel context.CancelFunc

	seq     atomic.Int64
	sendMu  sync.Mutex // sérialise les envois de commentaires
	mu      sync.Mutex // protège pending
	pending map[string]pendingAck

	closeOnce sync.Once
	closeErr  error

	// unknownSeen : types inconnus déjà journalisés ; lu et écrit par la seule
	// boucle de lecture (run), donc sans verrou.
	unknownSeen map[string]struct{}
}

var _ port.Sideband = (*sideband)(nil)

// pendingAck est une commande en attente : le canal de son résultat et le type
// d'événement qui l'acquitte (un acquittement d'un autre type ne la résout pas).
type pendingAck struct {
	ch      chan error
	ackType string
}

const (
	ackCommentary   = "session.commentary.appended"
	ackInstructions = "session.instructions.appended"
)

func newSideband(conn *live.SidebandConnection, p *Provider) *sideband {
	loopCtx, cancel := context.WithCancel(context.Background())
	s := &sideband{
		conn:   conn,
		p:      p,
		events: make(chan port.LiveEvent, eventBuffer),
		done:   make(chan struct{}),
		cancel: cancel,

		pending:     make(map[string]pendingAck),
		unknownSeen: make(map[string]struct{}),
	}
	go s.run(loopCtx)
	return s
}

// Events renvoie le canal des événements ; il est fermé après EventClosed.
func (s *sideband) Events() <-chan port.LiveEvent { return s.events }

// run lit les trames jusqu'à session.closed, une erreur de lecture ou l'abandon.
func (s *sideband) run(ctx context.Context) {
	// Ordre d'exécution : Abort, puis done, puis events. done doit être fermé
	// avant events pour qu'un Close appelé dès la fin du flux voie la session
	// terminée au lieu de tenter d'envoyer sur une connexion coupée.
	defer close(s.events)
	defer close(s.done)
	defer s.conn.Abort()
	for {
		raw, err := s.conn.RecvRaw(ctx)
		if err != nil {
			// Fin de connexion inattendue (ou abandon) : on signale la clôture.
			s.emit(ctx, port.LiveEvent{Type: port.EventClosed, Reason: port.ReasonConnectionLost})
			return
		}
		var f frame
		if json.Unmarshal(raw, &f) != nil {
			// Trame illisible : ignorée, jamais recopiée dans le journal.
			continue
		}
		s.route(f)
		ev, ok, closed := translate(f, s.p.log)
		if !ok && !closed {
			s.noteUnknown(f.Type)
		}
		if closed {
			s.emit(ctx, ev)
			return
		}
		if ok && !s.emit(ctx, ev) {
			return
		}
	}
}

// route livre les acquittements et erreurs de commandes aux appelants en attente.
// Une erreur rattachée à aucune commande en attente (sans client_event_id, ou
// arrivée après le délai d'acquittement) laisse une ligne Warn avec son code et
// son type tronqués, jamais son message (revue R2 de 023).
func (s *sideband) route(f frame) {
	switch f.Type {
	case ackCommentary, ackInstructions:
		s.resolve(f.ClientEventID, f.Type, nil)
	case "error":
		msg := strings.ReplaceAll(f.Error.Message, s.p.secret, "[masquée]")
		if !s.resolve(f.ClientEventID, "", fmt.Errorf("%w (code %q, type %q) : %s",
			port.ErrVoiceRefused, f.Error.Code, f.Error.Type, msg)) {
			s.p.log.Warn("erreur sideband non rattachée à une commande",
				"code", truncateLogValue(f.Error.Code), "type", truncateLogValue(f.Error.Type))
		}
	}
}

// emit publie sans bloquer indéfiniment : l'abandon libère la goroutine.
func (s *sideband) emit(ctx context.Context, e port.LiveEvent) bool {
	select {
	case s.events <- e:
		return true
	case <-ctx.Done():
		return false
	}
}

// Close envoie session.close puis attend la fin de la boucle ou l'expiration
// de ctx ; dans ce cas la connexion est abandonnée.
func (s *sideband) Close(ctx context.Context) error {
	s.closeOnce.Do(func() { s.closeErr = s.close(ctx) })
	return s.closeErr
}

func (s *sideband) close(ctx context.Context) error {
	select {
	case <-s.done:
		return nil // déjà terminée (session.closed ou coupure)
	default:
	}
	ev := live.ConnectClientEventUnionParam{OfSessionClose: &live.SessionCloseEventParam{}}
	ev.OfSessionClose.EventID = param.NewOpt("orchestrator-close")
	if err := s.conn.Send(ctx, ev); err != nil {
		s.cancel()
		<-s.done
		return s.p.wrap("envoi de session.close", err)
	}
	select {
	case <-s.done:
		return nil
	case <-ctx.Done():
		s.cancel()
		<-s.done
		return s.p.wrap("attente de session.closed", ctx.Err())
	}
}

// MaxCommentaryRunes borne le texte d'un commentaire (A8).
const MaxCommentaryRunes = 1000

// AppendCommentary envoie session.commentary.append puis attend l'acquittement
// (session.commentary.appended ou error portant le même client_event_id) au
// plus Options.AppendAckTimeout. Jamais de nouvelle tentative : un renvoi
// ferait dire la phrase deux fois.
func (s *sideband) AppendCommentary(ctx context.Context, delegationID, text string) error {
	ev := live.ConnectClientEventParamOfSessionCommentaryAppend(text, delegationID)
	return s.appendCommentary(ctx, "gc-"+delegationID, text, ev)
}

// AppendGeneralCommentary envoie session.commentary.append avec delegation_id
// nul (« contexte général de la session » du SDK) : un commentaire hors de
// toute délégation. Même acquittement, mêmes bornes et jamais de nouvelle
// tentative que AppendCommentary ; aucune politique de repli ici (elle vit
// dans la couche application).
func (s *sideband) AppendGeneralCommentary(ctx context.Context, text string) error {
	ev := live.ConnectClientEventParamOfSessionCommentaryAppend(text, "")
	ev.OfSessionCommentaryAppend.DelegationID = param.Null[string]()
	return s.appendCommentary(ctx, "gc-general", text, ev)
}

// AppendInstructions envoie session.instructions.append avec delegation_id nul
// (contexte général de la session) puis attend session.instructions.appended
// (ou error de même client_event_id). Même borne de taille que les
// commentaires, jamais de nouvelle tentative. Le texte est une consigne : il
// doit venir de l'orchestrateur, jamais d'un agent ni du client.
func (s *sideband) AppendInstructions(ctx context.Context, text string) error {
	ev := live.ConnectClientEventParamOfSessionInstructionsAppend(text, "")
	ev.OfSessionInstructionsAppend.DelegationID = param.Null[string]()
	return s.appendCommand(ctx, "gi-general", ackInstructions, text, ev,
		func(id string) { ev.OfSessionInstructionsAppend.EventID = param.NewOpt(id) })
}

func (s *sideband) appendCommentary(ctx context.Context, prefix, text string, ev live.ConnectClientEventUnionParam) error {
	return s.appendCommand(ctx, prefix, ackCommentary, text, ev,
		func(id string) { ev.OfSessionCommentaryAppend.EventID = param.NewOpt(id) })
}

// appendCommand valide le texte, fixe l'event_id (setID), envoie ev et attend
// l'acquittement de type ackType. prefix compose l'event_id : « <prefix>-<n> ».
func (s *sideband) appendCommand(ctx context.Context, prefix, ackType, text string, ev live.ConnectClientEventUnionParam, setID func(string)) error {
	if text == "" {
		return errors.New("commentaire vocal vide")
	}
	if n := utf8.RuneCountInString(text); n > MaxCommentaryRunes {
		return fmt.Errorf("commentaire vocal trop long (%d runes, maximum %d)", n, MaxCommentaryRunes)
	}
	select {
	case <-s.done:
		return errors.New("commentaire vocal impossible : la session voix est terminée")
	default:
	}

	eventID := fmt.Sprintf("%s-%d", prefix, s.seq.Add(1))
	ack := make(chan error, 1)
	s.mu.Lock()
	s.pending[eventID] = pendingAck{ch: ack, ackType: ackType}
	s.mu.Unlock()
	defer func() {
		s.mu.Lock()
		delete(s.pending, eventID)
		s.mu.Unlock()
	}()

	setID(eventID)
	s.sendMu.Lock() // le SDK refuse les envois concurrents en file
	err := s.conn.Send(ctx, ev)
	s.sendMu.Unlock()
	if err != nil {
		return s.p.wrap("envoi de la commande vocale", err)
	}
	s.p.log.Debug("envoi vocal envoyé", "event_id", eventID, "runes", utf8.RuneCountInString(text))

	timer := time.NewTimer(s.p.ackTimeout)
	defer timer.Stop()
	select {
	case err := <-ack:
		return err
	case <-s.done:
		return errors.New("commentaire vocal non acquitté : la session voix s'est terminée")
	case <-timer.C:
		s.p.log.Warn("commentaire vocal non acquitté", "event_id", eventID, "delai", s.p.ackTimeout)
		return fmt.Errorf("%w en %s", port.ErrVoiceNoAck, s.p.ackTimeout)
	case <-ctx.Done():
		return s.p.wrap("attente de l'acquittement du commentaire", ctx.Err())
	}
}

// Les erreurs rendues par appendCommand se classent pour la couche application :
// port.ErrVoiceRefused (événement error corrélé : la commande n'a pas été prise
// en compte) et port.ErrVoiceNoAck (délai dépassé : elle a pu être reçue). Les
// autres (envoi, session terminée, contexte) n'autorisent aucun repli.

// resolve livre l'acquittement (err nil) ou l'erreur d'une commande en attente.
// ackType est le type de l'événement d'acquittement (vide pour une erreur, qui
// résout toute commande). Renvoie vrai si une commande en attente portant
// clientEventID a été trouvée.
func (s *sideband) resolve(clientEventID, ackType string, err error) bool {
	if clientEventID == "" {
		return false
	}
	s.mu.Lock()
	p, ok := s.pending[clientEventID]
	s.mu.Unlock()
	if ok && (ackType == "" || ackType == p.ackType) {
		select {
		case p.ch <- err:
		default:
		}
	}
	return ok
}

type frame struct {
	Type          string `json:"type"`
	ClientEventID string `json:"client_event_id"`
	OffsetMs      int64  `json:"offset_ms"`
	Delegation    struct {
		ID string `json:"id"`
	} `json:"delegation"`
	Error struct {
		Code    string `json:"code"`
		Type    string `json:"type"`
		Message string `json:"message"`
	} `json:"error"`
	Delta   string `json:"delta"`
	StartMs int64  `json:"start_ms"`
	EndMs   int64  `json:"end_ms"`
	Reason  string `json:"reason"`
	Usage   struct {
		Seconds float64 `json:"seconds"`
	} `json:"usage"`
	ContextWindow struct {
		UsageRatio float64 `json:"usage_ratio"`
	} `json:"context_window"`
}

// knownFrameTypes : types de trame traités par translate ou route, ou
// volontairement ignorés. Une trame de type connu écartée par translate
// (contenu invalide, acquittement sans commande) n'est pas signalée comme
// inconnue.
var knownFrameTypes = map[string]struct{}{
	// Traduits par translate.
	"session.input_transcript.delta":  {},
	"session.output_transcript.delta": {},
	"session.output_audio.delta":      {},
	"session.usage.updated":           {},
	"session.delegation.created":      {},
	"session.closed":                  {},
	// Traités par route (acquittements et erreurs des commandes).
	ackCommentary:   {},
	ackInstructions: {},
	"error":         {},
	// Volontairement ignoré : copie de l'audio du micro, inutile à
	// l'orchestrateur [rt-gpt-live-sideband].
	"session.input_audio.append": {},
}

// noteUnknown journalise en Info (niveau du journal de production, revue R1
// de 023) le seul type d'une trame inconnue, une fois par type et par session,
// jamais sa charge utile (audio, transcription ou message d'erreur pourraient
// s'y trouver). Le type est tronqué et le nombre de types retenus borné, pour
// qu'un flux anormal ne gonfle ni la mémoire ni le journal.
func (s *sideband) noteUnknown(typ string) {
	if _, known := knownFrameTypes[typ]; known {
		return
	}
	typ = truncateLogValue(typ)
	if _, seen := s.unknownSeen[typ]; seen || len(s.unknownSeen) >= maxUnknownTypes {
		return
	}
	s.unknownSeen[typ] = struct{}{}
	s.p.log.Info("événement sideband inconnu ignoré", "type", typ)
}

// truncateLogValue coupe v à maxLoggedTypeBytes octets sans couper une rune.
func truncateLogValue(v string) string {
	if len(v) <= maxLoggedTypeBytes {
		return v
	}
	cut := maxLoggedTypeBytes
	for cut > 0 && !utf8.RuneStart(v[cut]) {
		cut--
	}
	return v[:cut]
}

// translate traduit une trame décodée. ok=false : trame ignorée (inconnue ou
// contenu invalide). closed=true : session.closed, ev est alors l'EventClosed
// portant la raison du fournisseur.
func translate(f frame, log *slog.Logger) (ev port.LiveEvent, ok, closed bool) {
	switch f.Type {
	case "session.input_transcript.delta":
		return port.LiveEvent{Type: port.EventInputTranscriptDelta, Text: f.Delta, StartMs: f.StartMs, EndMs: f.EndMs}, true, false
	case "session.output_transcript.delta":
		return port.LiveEvent{Type: port.EventOutputTranscriptDelta, Text: f.Delta, StartMs: f.StartMs, EndMs: f.EndMs}, true, false
	case "session.output_audio.delta":
		pcm, err := base64.StdEncoding.DecodeString(f.Delta)
		if err != nil {
			return ev, false, false
		}
		return port.LiveEvent{Type: port.EventOutputAudio, PCM: pcm}, true, false
	case "session.usage.updated":
		return port.LiveEvent{
			Type:         port.EventUsageUpdated,
			Seconds:      f.Usage.Seconds,
			ContextRatio: f.ContextWindow.UsageRatio,
		}, true, false
	case "session.delegation.created":
		if f.Delegation.ID == "" {
			// Sans identifiant, aucun commentaire ne peut être rattaché à la délégation.
			log.Warn("délégation sans identifiant ignorée", "offset_ms", f.OffsetMs)
			return ev, false, false
		}
		return port.LiveEvent{Type: port.EventDelegationCreated, DelegationID: f.Delegation.ID, OffsetMs: f.OffsetMs}, true, false
	case "session.closed":
		return port.LiveEvent{Type: port.EventClosed, Reason: f.Reason}, false, true
	}
	return ev, false, false
}

//go:build acceptance

package acceptance

import (
	"context"
	"encoding/json"
	"log/slog"
	"strings"
	"testing"
	"time"

	"github.com/a2aproject/a2a-go/v2/a2a"
	"github.com/a2aproject/a2a-go/v2/a2asrv"

	"github.com/b-fontaine/ai_voice_ui/backend/orchestrator/internal/contracttest"
)

// Fil A2UI v1.0 (spec 024, T02) : l'orchestrateur n'admet en direct que la version
// "1.0", avec la liaison `data: {"@path": …}` et le catalogId configuré
// (A2UI_CATALOG_ID du compose). Les messages sont écrits ici en ligne, sans lire
// le contrat : le test vérifie le fil en boîte noire.

// wireVersion est la seule version A2UI admise en direct (plan 024, C2).
const wireVersion = "1.0"

// v10KPI renvoie les trois messages A2UI v1.0 de la surface `kpi` (acte 1), avec le
// catalogId du compose. Uniquement map[string]any et []any : le magasin de tâches
// copie par gob.
func v10KPI() []map[string]any {
	return []map[string]any{
		{"version": wireVersion, "createSurface": map[string]any{
			"surfaceId": "kpi", "catalogId": genesisCatalogID, "sendDataModel": false,
		}},
		{"version": wireVersion, "updateComponents": map[string]any{
			"surfaceId": "kpi",
			"components": []any{
				map[string]any{"id": "root", "component": "KeyIndicator", "data": map[string]any{"@path": "/kpi"}},
			},
		}},
		{"version": wireVersion, "updateDataModel": map[string]any{
			"surfaceId": "kpi", "path": "/kpi", "value": map[string]any{
				"label": "Sessions sans crash", "value": kpiValue, "trend": "−0,36 pt",
				"threshold": "≥ 99,50 %", "status": "risk", "statusLabel": "À risque",
			},
		}},
	}
}

// startLoggedGenesisApp lance l'orchestrateur avec la configuration genesis du compose
// et capture ses journaux, où figure le code fermé de chaque refus.
func startLoggedGenesisApp(t *testing.T, agentCardURL string) (logs *syncBuffer, live *fakeDelegatingLive, feed *appFeed) {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 20*time.Second)
	t.Cleanup(cancel)
	logs = &syncBuffer{}
	srv, live := startDelegatingAppLogged(t, slog.New(slog.NewTextHandler(logs, nil)), []string{agentCardURL},
		withEnv(map[string]string{
			"A2UI_CATALOG_ID":        genesisCatalogID,
			"A2UI_COMPONENTS":        genesisComponents,
			"A2UI_ALLOWED_PROPS":     "id,component,data",
			"A2UI_BINDING_PROPS":     "data",
			"A2UI_WRITABLE_SUBPATHS": "/checklist/decisionStatus:string",
		}))
	feed = dialAppFeed(ctx, t, srv)
	postSessionAndRelease(t, srv, live)
	return logs, live, feed
}

// requireHonestFailureCommentary vérifie le commentaire d'échec (traité comme en B2).
func requireHonestFailureCommentary(t *testing.T, live *fakeDelegatingLive) {
	t.Helper()
	all := live.WaitCommentaries(2, 5*time.Second)
	if len(all) != 2 {
		t.Fatalf("%d commentaire(s), attendu 2 (générique puis échec) : %+v", len(all), all)
	}
	text := all[1].Text
	if strings.Contains(text, "99,57") {
		t.Fatalf("le commentaire d'échec cite la valeur de l'agent malgré le refus : %q", text)
	}
	if !containsAny(strings.ToLower(text), failureWords) {
		t.Fatalf("le commentaire %q ne dit pas que l'agent a échoué (mots attendus : %v)", text, failureWords)
	}
}

// B3ter — Un message A2UI de la version héritée (0.9) est refusé `bad_version`
// (spec 024, règle 1). La version héritée est lue dans la fixture
// invalid/bad_version_v09.jsonl du contrat (contracttest.LegacyVersion).
//
// Étant donné l'orchestrateur configuré comme le compose (catalogue genesis) et un
// agent A2A de test qui émet un createSurface de la version héritée, par ailleurs
// bien formé ;
// quand le modèle délègue ;
// alors aucun message a2ui n'est relayé, l'app reçoit agent.activity failed avec le
// détail « A2UI invalide », la voix reçoit un commentaire d'échec honnête, et le
// refus est journalisé avec le code fermé `bad_version`.
func TestB3ter_V09MessageIsRejectedBadVersion(t *testing.T) {
	legacy := map[string]any{"version": contracttest.LegacyVersion(), "createSurface": map[string]any{
		"surfaceId": "kpi", "catalogId": genesisCatalogID, "sendDataModel": false,
	}}
	agent := startTestAgent(t, func(_ context.Context, ec *a2asrv.ExecutorContext, emit func(a2a.Event) bool) {
		if !emit(a2uiStatus(ec, legacy)) {
			return
		}
		completedWithSummary(ec, emit)
	})
	logs, live, feed := startLoggedGenesisApp(t, agent.CardURL())

	for {
		env := feed.nextDomain(t, 10*time.Second)
		if env.Type == "a2ui" {
			t.Fatalf("message A2UI de la version héritée relayé à l'app : %s", env.Data)
		}
		if a := decodeActivity(t, env); a.State == "failed" {
			if a.Detail != "A2UI invalide" {
				t.Fatalf("agent.activity failed : detail = %q, attendu « A2UI invalide »", a.Detail)
			}
			break
		}
	}
	if env, ok := feed.next(300*time.Millisecond, isA2UIOrActivity); ok && env.Type == "a2ui" {
		t.Fatalf("message A2UI relayé après le refus : %s", env.Data)
	}
	requireHonestFailureCommentary(t, live)
	if !strings.Contains(logs.String(), "bad_version") {
		t.Fatalf("le refus n'est pas journalisé avec le code bad_version ; journaux :\n%s", logs.String())
	}
}

// B3ter bis — Flux partiel : un message de la version héritée après une surface
// v1.0 est compensé.
//
// Étant donné un agent A2A de test qui émet un createSurface v1.0 valide puis un
// updateComponents de la version héritée (liaison sans « @ ») ;
// quand le modèle délègue ;
// alors l'app reçoit, dans cet ordre : agent.activity working, a2ui createSurface
// (v1.0), a2ui deleteSurface « 1.0 » de la même surface émis par l'orchestrateur,
// puis agent.activity failed « A2UI invalide » ; rien d'autre n'est relayé ; le
// refus est journalisé `bad_version` ; la voix reçoit un commentaire d'échec honnête.
func TestB3ter_V09AfterV10SurfaceIsCompensated(t *testing.T) {
	v10 := v10KPI()
	legacy := map[string]any{"version": contracttest.LegacyVersion(), "updateComponents": map[string]any{
		"surfaceId": "kpi",
		"components": []any{
			map[string]any{"id": "root", "component": "KeyIndicator", "data": map[string]any{"path": "/kpi"}},
		},
	}}
	agent := startTestAgent(t, func(_ context.Context, ec *a2asrv.ExecutorContext, emit func(a2a.Event) bool) {
		for _, m := range []map[string]any{v10[0], legacy, v10[2]} {
			if !emit(a2uiStatus(ec, m)) {
				return
			}
		}
		completedWithSummary(ec, emit)
	})
	logs, live, feed := startLoggedGenesisApp(t, agent.CardURL())

	working := decodeActivity(t, feed.nextDomain(t, 10*time.Second))
	if working.State != "working" || working.Task == "" {
		t.Fatalf("premier message = %+v, attendu agent.activity working avec une tâche", working)
	}

	env := feed.nextDomain(t, 5*time.Second)
	if env.Type != "a2ui" {
		t.Fatalf("deuxième message = %q (%s), attendu a2ui createSurface v1.0 relayé", env.Type, env.Data)
	}
	if op, surface, _ := a2uiBody(t, env); op != "createSurface" || surface != "kpi" {
		t.Fatalf("deuxième message a2ui = %s, attendu le createSurface de « kpi »", env.Data)
	}

	env = feed.nextDomain(t, 5*time.Second)
	if env.Type != "a2ui" {
		t.Fatalf("troisième message = %q (%s), attendu a2ui deleteSurface", env.Type, env.Data)
	}
	var del map[string]any
	if err := json.Unmarshal(env.Data, &del); err != nil {
		t.Fatalf("data a2ui illisible %s : %v", env.Data, err)
	}
	if del["version"] != wireVersion || a2uiOp(t, del) != "deleteSurface" {
		t.Fatalf("troisième message a2ui = %v, attendu un deleteSurface %q", del, wireVersion)
	}
	if body, _ := del["deleteSurface"].(map[string]any); body["surfaceId"] != "kpi" {
		t.Fatalf("deleteSurface = %v, attendu surfaceId « kpi »", del["deleteSurface"])
	}
	if env.Agent != orchestratorName {
		t.Fatalf("enveloppe de la compensation : agent = %q, attendu %q", env.Agent, orchestratorName)
	}

	failed := decodeActivity(t, feed.nextDomain(t, 5*time.Second))
	if failed.State != "failed" || failed.Detail != "A2UI invalide" || failed.Task != working.Task {
		t.Fatalf("dernier message = %+v, attendu failed / « A2UI invalide » / tâche %q", failed, working.Task)
	}
	if env, ok := feed.next(400*time.Millisecond, isA2UIOrActivity); ok {
		t.Fatalf("message %s relayé après l'échec : %s", env.Type, env.Data)
	}
	requireHonestFailureCommentary(t, live)
	if !strings.Contains(logs.String(), "bad_version") {
		t.Fatalf("le refus n'est pas journalisé avec le code bad_version ; journaux :\n%s", logs.String())
	}
}

// B3ter ter — Un flux A2UI v1.0 bien formé est relayé tel quel.
//
// Étant donné un agent A2A de test qui émet la surface `kpi` en v1.0 (catalogId du
// compose, liaison `data: {"@path": "/kpi"}`, `updateDataModel.path` sans `@`) ;
// quand le modèle délègue ;
// alors l'app reçoit les trois messages, inchangés et dans l'ordre, puis
// agent.activity completed ; aucun refus n'est journalisé.
func TestB3ter_V10MessagesAreRelayed(t *testing.T) {
	want := v10KPI()
	agent := startTestAgent(t, func(_ context.Context, ec *a2asrv.ExecutorContext, emit func(a2a.Event) bool) {
		for _, m := range v10KPI() {
			if !emit(a2uiStatus(ec, m)) {
				return
			}
		}
		completedWithSummary(ec, emit)
	})
	logs, _, feed := startLoggedGenesisApp(t, agent.CardURL())

	var got []map[string]any
	for {
		env := feed.nextDomain(t, 10*time.Second)
		if env.Type == "a2ui" {
			var m map[string]any
			if err := json.Unmarshal(env.Data, &m); err != nil {
				t.Fatalf("data a2ui illisible %s : %v", env.Data, err)
			}
			got = append(got, m)
			continue
		}
		a := decodeActivity(t, env)
		if a.State == "failed" {
			t.Fatalf("flux v1.0 refusé : agent.activity %+v ; journaux :\n%s", a, logs.String())
		}
		if a.State == "completed" {
			break
		}
	}
	if len(got) != len(want) {
		t.Fatalf("%d message(s) a2ui relayé(s), attendu %d : %v", len(got), len(want), got)
	}
	for i := range want {
		w, _ := json.Marshal(want[i])
		g, _ := json.Marshal(got[i])
		if string(w) != string(g) {
			t.Errorf("message a2ui %d :\n got  %s\n want %s", i+1, g, w)
		}
	}
	if strings.Contains(logs.String(), "message A2UI refusé") {
		t.Fatalf("un message v1.0 a été refusé ; journaux :\n%s", logs.String())
	}
}

// B3quater — Un updateComponents sans composant `root` est refusé `missing_root`
// (spec 026, pdr-0102) et la surface déjà créée est compensée.
//
// Étant donné un agent A2A de test qui émet un createSurface v1.0 valide, puis un
// updateComponents dont l'unique composant, valide, a un id différent de `root`,
// puis l'updateDataModel ;
// quand le modèle délègue ;
// alors l'app reçoit, dans cet ordre : agent.activity working, a2ui createSurface,
// a2ui deleteSurface « 1.0 » de la même surface émis par l'orchestrateur, puis
// agent.activity failed « A2UI invalide » ; rien d'autre n'est relayé (ni
// l'updateComponents ni la suite) ; le refus est journalisé `missing_root` ; la
// voix reçoit un commentaire d'échec honnête.
func TestB3quater_UpdateWithoutRootIsRefusedAndCompensated(t *testing.T) {
	v10 := v10KPI()
	withoutRoot := map[string]any{"version": wireVersion, "updateComponents": map[string]any{
		"surfaceId": "kpi",
		"components": []any{
			map[string]any{"id": "indicator", "component": "KeyIndicator", "data": map[string]any{"@path": "/kpi"}},
		},
	}}
	agent := startTestAgent(t, func(_ context.Context, ec *a2asrv.ExecutorContext, emit func(a2a.Event) bool) {
		for _, m := range []map[string]any{v10[0], withoutRoot, v10[2]} {
			if !emit(a2uiStatus(ec, m)) {
				return
			}
		}
		completedWithSummary(ec, emit)
	})
	logs, live, feed := startLoggedGenesisApp(t, agent.CardURL())

	working := decodeActivity(t, feed.nextDomain(t, 10*time.Second))
	if working.State != "working" || working.Task == "" {
		t.Fatalf("premier message = %+v, attendu agent.activity working avec une tâche", working)
	}

	env := feed.nextDomain(t, 5*time.Second)
	if env.Type != "a2ui" {
		t.Fatalf("deuxième message = %q (%s), attendu a2ui createSurface relayé", env.Type, env.Data)
	}
	if op, surface, _ := a2uiBody(t, env); op != "createSurface" || surface != "kpi" {
		t.Fatalf("deuxième message a2ui = %s, attendu le createSurface de « kpi »", env.Data)
	}

	env = feed.nextDomain(t, 5*time.Second)
	if env.Type != "a2ui" {
		t.Fatalf("troisième message = %q (%s), attendu a2ui deleteSurface (compensation)", env.Type, env.Data)
	}
	var del map[string]any
	if err := json.Unmarshal(env.Data, &del); err != nil {
		t.Fatalf("data a2ui illisible %s : %v", env.Data, err)
	}
	if del["version"] != wireVersion || a2uiOp(t, del) != "deleteSurface" {
		t.Fatalf("troisième message a2ui = %v, attendu un deleteSurface %q (l'updateComponents sans root a été accepté)", del, wireVersion)
	}
	if body, _ := del["deleteSurface"].(map[string]any); body["surfaceId"] != "kpi" {
		t.Fatalf("deleteSurface = %v, attendu surfaceId « kpi »", del["deleteSurface"])
	}
	if env.Agent != orchestratorName {
		t.Fatalf("enveloppe de la compensation : agent = %q, attendu %q", env.Agent, orchestratorName)
	}

	failed := decodeActivity(t, feed.nextDomain(t, 5*time.Second))
	if failed.State != "failed" || failed.Detail != "A2UI invalide" || failed.Task != working.Task {
		t.Fatalf("dernier message = %+v, attendu failed / « A2UI invalide » / tâche %q", failed, working.Task)
	}
	if env, ok := feed.next(400*time.Millisecond, isA2UIOrActivity); ok {
		t.Fatalf("message %s relayé après l'échec : %s", env.Type, env.Data)
	}
	requireHonestFailureCommentary(t, live)
	if !strings.Contains(logs.String(), "missing_root") {
		t.Fatalf("le refus n'est pas journalisé avec le code missing_root ; journaux :\n%s", logs.String())
	}
}

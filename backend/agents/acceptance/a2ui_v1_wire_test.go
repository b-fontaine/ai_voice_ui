//go:build acceptance

package acceptance

import (
	"fmt"
	"strings"
	"testing"

	"github.com/a2aproject/a2a-go/v2/a2a"
)

// Fil A2UI v1.0 (spec 024, T02) : chaque message émis par les vrais binaires d'agent
// porte la version "1.0" ; chaque composant lie `data` par {"@path": "/<surface>"},
// jamais par {"path": …} ; `updateDataModel.path` reste une chaîne, sans `@`.

// wireVersion est la seule version A2UI émise par les agents (plan 024, C2).
const wireVersion = "1.0"

// actionKey est la clé de metadata A2A qui porte une action de la Barre d'actions.
const actionKey = "genesis/action"

// checkV10Message renvoie les écarts d'un message A2UI au fil v1.0.
func checkV10Message(m map[string]any) []string {
	var errs []string
	if v := m["version"]; v != wireVersion {
		errs = append(errs, fmt.Sprintf("version = %v, attendu %q", v, wireVersion))
	}
	switch kindOf(m) {
	case "updateComponents":
		body, _ := m["updateComponents"].(map[string]any)
		surface, _ := body["surfaceId"].(string)
		comps, _ := body["components"].([]any)
		if len(comps) == 0 {
			errs = append(errs, "updateComponents sans composant")
		}
		for _, c := range comps {
			comp, _ := c.(map[string]any)
			data, has := comp["data"]
			if !has {
				continue
			}
			binding, _ := data.(map[string]any)
			want := "/" + surface
			if len(binding) != 1 || binding["@path"] != want {
				errs = append(errs, fmt.Sprintf("composant %v : data = %v, attendu {\"@path\": %q}", comp["id"], data, want))
			}
		}
	case "updateDataModel":
		body, _ := m["updateDataModel"].(map[string]any)
		if _, has := body["@path"]; has {
			errs = append(errs, "updateDataModel porte « @path » : la clé reste « path »")
		}
		p, ok := body["path"].(string)
		if !ok || p == "" || strings.HasPrefix(p, "@") {
			errs = append(errs, fmt.Sprintf("updateDataModel.path = %v, attendu une chaîne JSON Pointer sans @", body["path"]))
		}
	}
	return errs
}

// requireV10 vérifie que chaque message du flux est au fil v1.0.
func requireV10(t *testing.T, label string, msgs []map[string]any) {
	t.Helper()
	if len(msgs) == 0 {
		t.Fatalf("%s : aucun message A2UI émis", label)
	}
	for i, m := range msgs {
		for _, e := range checkV10Message(m) {
			t.Errorf("%s, message %d (%s) : %s", label, i+1, kindOf(m), e)
		}
	}
}

// W-Go-1 — Acte 1 : les trois agents émettent leurs surfaces en A2UI v1.0.
//
// Étant donné les vrais binaires Qualité, Voix du client et Livraison ;
// quand l'orchestrateur demande « Prépare la release 3.4 » sans surface active ;
// alors chaque message A2UI porte "version":"1.0", chaque composant lie `data` par
// {"@path": "/<surface>"} et `updateDataModel.path` reste une chaîne sans `@`.
func TestA2UIV10_Act1MessagesAreV10(t *testing.T) {
	for _, tc := range genesisCases {
		t.Run(tc.name, func(t *testing.T) {
			base := startBinary(t, tc.binary)
			_, events := genesisAsk(t, base, a2a.NewContextID(), "Prépare la release 3.4",
				map[string]any{activeSurfacesKey: []any{}})
			if st := stateOf(events[len(events)-1]); st != a2a.TaskStateCompleted {
				t.Fatalf("état final %q, attendu completed", st)
			}
			msgs, _ := streamContent(events)
			requireV10(t, tc.name, msgs)
		})
	}
}

// W-Go-2 — Décision de Livraison (acte 3) : le changement d'état est en A2UI v1.0.
//
// Étant donné le vrai binaire Livraison et les surfaces `checklist` et `actions`
// actives ;
// quand l'orchestrateur transmet l'action « block_release » ou « validate_release » ;
// alors l'unique message émis est un updateDataModel "1.0" dont `path` est la chaîne
// « /checklist/decisionStatus » (sans `@`).
func TestA2UIV10_DeliveryDecisionIsV10(t *testing.T) {
	base := startBinary(t, "agent-delivery")
	for _, action := range []string{"block_release", "validate_release"} {
		t.Run(action, func(t *testing.T) {
			_, events := genesisAsk(t, base, a2a.NewContextID(), action, map[string]any{
				actionKey:         map[string]any{"name": action},
				activeSurfacesKey: []any{"checklist", "actions"},
			})
			if st := stateOf(events[len(events)-1]); st != a2a.TaskStateCompleted {
				t.Fatalf("état final %q, attendu completed", st)
			}
			msgs, _ := streamContent(events)
			if len(msgs) != 1 || kindOf(msgs[0]) != "updateDataModel" {
				t.Fatalf("messages %v, attendu un seul updateDataModel", msgs)
			}
			requireV10(t, action, msgs)
			body, _ := msgs[0]["updateDataModel"].(map[string]any)
			if body["path"] != "/checklist/decisionStatus" {
				t.Errorf("updateDataModel.path = %v, attendu « /checklist/decisionStatus »", body["path"])
			}
		})
	}
}

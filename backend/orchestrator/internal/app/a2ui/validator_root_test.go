package a2ui_test

import (
	"errors"
	"fmt"
	"strings"
	"testing"

	"github.com/b-fontaine/ai_voice_ui/backend/orchestrator/internal/app/a2ui"
)

func wantValidationCode(t *testing.T, v *a2ui.Validator, raw, code string) *a2ui.ValidationError {
	t.Helper()
	_, err := v.Validate(parse(t, raw))
	var ve *a2ui.ValidationError
	if !errors.As(err, &ve) {
		t.Fatalf("*ValidationError attendue, obtenu %v", err)
	}
	if ve.Code != code {
		t.Fatalf("code = %q, attendu %q (%s)", ve.Code, code, ve.Detail)
	}
	return ve
}

func TestValidateRefusesUpdateComponentsWithoutRoot(t *testing.T) {
	v := newValidator(t)
	ve := wantValidationCode(t, v,
		`{"version":"1.0","updateComponents":{"surfaceId":"s","components":[{"id":"main","component":"Text","text":"x"}]}}`,
		"missing_root")
	if strings.Contains(ve.Detail, "main") {
		t.Errorf("le détail ne doit pas citer de valeur reçue : %q", ve.Detail)
	}
}

func TestValidateAcceptsUpdateComponentsWithRoot(t *testing.T) {
	v := newValidator(t)
	if _, err := v.Validate(parse(t,
		`{"version":"1.0","updateComponents":{"surfaceId":"s","components":[{"id":"main","component":"Text","text":"x"},{"id":"root","component":"Column","children":["main"]}]}}`)); err != nil {
		t.Fatalf("lot avec root refusé : %v", err)
	}
}

// Les refus de composants gardent la priorité sur l'absence de root.
func TestValidateMissingRootComesAfterComponentRefusals(t *testing.T) {
	v := newValidator(t)
	wantValidationCode(t, v,
		`{"version":"1.0","updateComponents":{"surfaceId":"s","components":[{"id":"main","component":"Button"}]}}`,
		"component_not_allowed")
	wantValidationCode(t, v,
		`{"version":"1.0","updateComponents":{"surfaceId":"s","components":[{"id":"a","component":"Text","text":"x"},{"id":"a","component":"Text","text":"x"}]}}`,
		"duplicate_component_id")
}

// Le contrôle est sans état : sur une surface inconnue, c'est missing_root et non unknown_surface.
func TestValidateMissingRootOnUnknownSurface(t *testing.T) {
	v := newValidator(t)
	wantValidationCode(t, v,
		`{"version":"1.0","updateComponents":{"surfaceId":"inconnue","components":[{"id":"main","component":"Text","text":"x"}]}}`,
		"missing_root")
}

// Cas de la table (les mêmes seront écrits côté Dart) : un lot sans root qui
// déclenche un code prioritaire de pdr-0102 D3 reçoit ce code, jamais missing_root.
//   - bad_component_count : liste vide ; liste trop longue (101 > 100)
//   - bad_component : élément non objet ; id manquant
//   - duplicate_component_id : deux composants de même id
//   - component_not_allowed : composant hors liste blanche
//   - bad_property : clé réservée « @checks » (le validateur de test n'a pas de liste blanche de propriétés)
//   - bad_children : child non chaîne ; children invalide
func TestValidateNoRootKeepsPriorityCodes(t *testing.T) {
	tooMany := make([]string, 101)
	for i := range tooMany {
		tooMany[i] = fmt.Sprintf(`{"id":"c%d","component":"Text","text":"x"}`, i)
	}
	cases := []struct{ name, components, code string }{
		{"liste vide", `[]`, "bad_component_count"},
		{"liste trop longue", "[" + strings.Join(tooMany, ",") + "]", "bad_component_count"},
		{"élément non objet", `["main"]`, "bad_component"},
		{"id manquant", `[{"component":"Text","text":"x"}]`, "bad_component"},
		{"id dupliqué", `[{"id":"a","component":"Text","text":"x"},{"id":"a","component":"Text","text":"x"}]`, "duplicate_component_id"},
		{"composant hors liste", `[{"id":"main","component":"Button"}]`, "component_not_allowed"},
		{"propriété réservée", `[{"id":"main","component":"Text","@checks":[]}]`, "bad_property"},
		{"child non chaîne", `[{"id":"main","component":"Column","child":1}]`, "bad_children"},
		{"children invalide", `[{"id":"main","component":"Column","children":"x"}]`, "bad_children"},
	}
	v := newValidator(t)
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			wantValidationCode(t, v,
				`{"version":"1.0","updateComponents":{"surfaceId":"s","components":`+tc.components+`}}`,
				tc.code)
		})
	}
}

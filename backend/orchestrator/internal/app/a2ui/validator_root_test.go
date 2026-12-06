package a2ui_test

import (
	"errors"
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

// Un message refusé par le validateur n'atteint pas le registre : il n'est pas compté dans message_cap.
func TestMissingRootRefusalIsNotCountedInMessageCap(t *testing.T) {
	v := newValidator(t)
	r := newRegistry(t)
	if err := r.Apply("a", "t", create("s")); err != nil {
		t.Fatal(err)
	}
	for i := 1; i < 63; i++ {
		if err := r.Apply("a", "t", data("s")); err != nil {
			t.Fatalf("message %d : %v", i+1, err)
		}
	}
	for i := 0; i < 5; i++ {
		wantValidationCode(t, v,
			`{"version":"1.0","updateComponents":{"surfaceId":"s","components":[{"id":"main","component":"Text","text":"x"}]}}`,
			"missing_root")
	}
	if err := r.Apply("a", "t", data("s")); err != nil {
		t.Fatalf("le 64e message doit passer : %v", err)
	}
}

//go:build acceptance

package acceptance

import "testing"

// 023 T01 : le modèle Live par défaut de la démo est gpt-live-1.1 (pdr-0092, dépréciation
// officielle de gpt-live-1). Le défaut est lu dans docker-compose.yaml, seule source de la
// configuration de la démo ; VOICE_MODEL=gpt-live-1 reste possible en surcharge.
func TestComposeVoiceModelDefault_IsGptLive11(t *testing.T) {
	const want = "gpt-live-1.1"
	if got := composeDefault(t, "VOICE_MODEL"); got != want {
		t.Fatalf("défaut de VOICE_MODEL dans docker-compose.yaml = %q, attendu %q", got, want)
	}
}

// parseComposeDefaults lit toute variable `${NOM:-défaut}` et ignore une variable absente
// (composeDefault en fait alors un échec, sans défaut vide silencieux).
func TestComposeDefaults_ReadsAnyVariable(t *testing.T) {
	env := parseComposeDefaults(composeSample + "      VOICE_MODEL: ${VOICE_MODEL:-gpt-live-1.1}\n")
	if env["VOICE_MODEL"] != "gpt-live-1.1" || env["VOICE_OVERLAP_MIN_WORDS"] != "1" {
		t.Fatalf("env = %v", env)
	}
	if _, ok := parseComposeDefaults(composeSample)["VOICE_MODEL"]; ok {
		t.Fatal("VOICE_MODEL absente du contenu : aucune valeur attendue")
	}
}

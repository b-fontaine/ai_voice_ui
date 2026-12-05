package contracttest_test

import (
	"os"
	"path/filepath"
	"testing"

	"github.com/b-fontaine/ai_voice_ui/backend/orchestrator/internal/contracttest"
)

// Le chemin renvoyé désigne bien le contrat v2 : catalogue, exemples et fixtures
// négatives présents.
func TestDirPointsToTheGenesisV2Contract(t *testing.T) {
	if got := filepath.Base(contracttest.Dir()); got != "v2" {
		t.Errorf("Dir() = %s, attendu …/genesis/v2", contracttest.Dir())
	}
	if _, err := os.Stat(filepath.Join(contracttest.Dir(), "catalog.json")); err != nil {
		t.Errorf("catalog.json introuvable : %v", err)
	}
	if _, err := os.Stat(filepath.Join(contracttest.ExamplesDir(), "act1-kpi.jsonl")); err != nil {
		t.Errorf("exemple act1-kpi.jsonl introuvable : %v", err)
	}
	if _, err := os.Stat(filepath.Join(contracttest.InvalidDir(), "expected.json")); err != nil {
		t.Errorf("invalid/expected.json introuvable : %v", err)
	}
}

// La version refusée est celle de la fixture bad_version_v09 du contrat : non vide
// et différente de la protocolVersion en vigueur.
func TestLegacyVersionComesFromTheBadVersionFixture(t *testing.T) {
	got := contracttest.LegacyVersion()
	if got == "" || got == "1.0" {
		t.Fatalf("LegacyVersion() = %q, attendu la version héritée de invalid/bad_version_v09.jsonl", got)
	}
}

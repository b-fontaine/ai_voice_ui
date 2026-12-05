package contracttest_test

import (
	"os"
	"path/filepath"
	"testing"

	"github.com/b-fontaine/ai_voice_ui/backend/agents/internal/contracttest"
)

// Le chemin renvoyé désigne bien le contrat v2 : catalogue et exemples présents.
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
}

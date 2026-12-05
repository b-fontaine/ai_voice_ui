package a2ui_test

import (
	"encoding/json"
	"os"
	"path/filepath"
	"testing"

	"github.com/b-fontaine/ai_voice_ui/backend/orchestrator/internal/app/a2ui"
	"github.com/b-fontaine/ai_voice_ui/backend/orchestrator/internal/contracttest"
)

// Source unique de version (plan 024, P7) : a2ui.Version est la protocolVersion
// déclarée par le contrat genesis/v2.
func TestVersionMatchesTheContractProtocolVersion(t *testing.T) {
	raw, err := os.ReadFile(filepath.Join(contracttest.Dir(), "catalog.json"))
	if err != nil {
		t.Fatalf("catalog.json illisible : %v", err)
	}
	var cat struct {
		ProtocolVersion string `json:"protocolVersion"`
	}
	if err := json.Unmarshal(raw, &cat); err != nil {
		t.Fatal(err)
	}
	if cat.ProtocolVersion == "" || a2ui.Version != cat.ProtocolVersion {
		t.Fatalf("a2ui.Version = %q, protocolVersion du contrat = %q", a2ui.Version, cat.ProtocolVersion)
	}
}

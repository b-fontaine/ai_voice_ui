package kit_test

import (
	"encoding/json"
	"os"
	"path/filepath"
	"testing"

	"github.com/b-fontaine/ai_voice_ui/backend/agents/internal/contracttest"
	"github.com/b-fontaine/ai_voice_ui/backend/agents/internal/kit"
)

// La version émise par les agents est celle du contrat en vigueur : kit.A2UIVersion égale
// le protocolVersion de contracts/a2ui/genesis/v2/catalog.json (plan 024, C2 et P7).
func TestA2UIVersionIsTheContractProtocolVersion(t *testing.T) {
	raw, err := os.ReadFile(filepath.Join(contracttest.Dir(), "catalog.json"))
	if err != nil {
		t.Fatalf("catalogue du contrat : %v", err)
	}
	var catalog struct {
		ProtocolVersion string `json:"protocolVersion"`
	}
	if err := json.Unmarshal(raw, &catalog); err != nil {
		t.Fatalf("catalogue du contrat : %v", err)
	}
	if catalog.ProtocolVersion == "" {
		t.Fatal("protocolVersion absent du catalogue du contrat")
	}
	if kit.A2UIVersion != catalog.ProtocolVersion {
		t.Errorf("kit.A2UIVersion = %q, protocolVersion du contrat = %q", kit.A2UIVersion, catalog.ProtocolVersion)
	}
}

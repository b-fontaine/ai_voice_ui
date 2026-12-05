// Package contracttest donne aux tests du module le chemin du contrat A2UI Genesis en
// vigueur (contracts/a2ui/genesis/v2, A2UI v1.0), depuis n'importe quel paquet
// (plan 024, P7). Le code de production ne lit jamais contracts/ : seuls les tests
// importent ce paquet.
package contracttest

import (
	"bytes"
	"encoding/json"
	"os"
	"path/filepath"
	"runtime"
)

// Dir renvoie le chemin absolu de contracts/a2ui/genesis/v2 à la racine du dépôt.
func Dir() string {
	_, file, _, _ := runtime.Caller(0)
	// file = <racine>/backend/orchestrator/internal/contracttest/contracttest.go
	return filepath.Join(filepath.Dir(file), "..", "..", "..", "..", "contracts", "a2ui", "genesis", "v2")
}

// ExamplesDir renvoie le dossier des exemples JSONL du contrat.
func ExamplesDir() string {
	return filepath.Join(Dir(), "examples")
}

// InvalidDir renvoie le dossier des fixtures négatives du contrat.
func InvalidDir() string {
	return filepath.Join(Dir(), "invalid")
}

// LegacyVersion renvoie la version A2UI héritée que le fil refuse (bad_version),
// lue dans la fixture négative invalid/bad_version_v09.jsonl du contrat : les tests
// qui émettent un message de l'ancienne version ne la recopient pas.
func LegacyVersion() string {
	raw, err := os.ReadFile(filepath.Join(InvalidDir(), "bad_version_v09.jsonl"))
	if err != nil {
		panic("contracttest : fixture bad_version_v09.jsonl illisible : " + err.Error())
	}
	line, _, _ := bytes.Cut(raw, []byte("\n"))
	var msg struct {
		Version string `json:"version"`
	}
	if err := json.Unmarshal(line, &msg); err != nil || msg.Version == "" {
		panic("contracttest : version absente de bad_version_v09.jsonl")
	}
	return msg.Version
}

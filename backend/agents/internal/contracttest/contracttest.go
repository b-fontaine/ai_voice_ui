// Package contracttest donne aux tests du module le chemin du contrat A2UI Genesis en
// vigueur (contracts/a2ui/genesis/v2, A2UI v1.0), depuis n'importe quel paquet
// (plan 024, P7). Le code de production ne lit jamais contracts/ : seuls les tests
// importent ce paquet.
package contracttest

import (
	"path/filepath"
	"runtime"
)

// Dir renvoie le chemin absolu de contracts/a2ui/genesis/v2 à la racine du dépôt.
func Dir() string {
	_, file, _, _ := runtime.Caller(0)
	// file = <racine>/backend/agents/internal/contracttest/contracttest.go
	return filepath.Join(filepath.Dir(file), "..", "..", "..", "..", "contracts", "a2ui", "genesis", "v2")
}

// ExamplesDir renvoie le dossier des exemples JSONL du contrat.
func ExamplesDir() string {
	return filepath.Join(Dir(), "examples")
}

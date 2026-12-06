package bootstrap

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
	"unicode/utf8"
)

// realInstructionsPath est le fichier livré dans l'image (monté par le compose).
func realInstructionsPath() string {
	return filepath.Join("..", "..", "config", "voice-instructions.fr.md")
}

func TestVoiceInstructionsDelegateAnyDisplayRequest(t *testing.T) {
	raw, err := os.ReadFile(realInstructionsPath())
	if err != nil {
		t.Fatalf("lecture des instructions : %v", err)
	}
	text := string(raw)
	for _, want := range []string{
		"délègue toujours",
		"Ne cite jamais un chiffre",
		"graphique",
		"écran",
		"tableau",
		"composant",
		"même hors sujet ou impossible",
		"ne la refuses jamais toi-même",
		"laisses l'orchestrateur répondre",
	} {
		if !strings.Contains(text, want) {
			t.Errorf("instructions vocales : %q absent", want)
		}
	}
}

func TestVoiceInstructionsFileLoadsInNew(t *testing.T) {
	cfg := testConfig(t)
	cfg.InstructionsFile = realInstructionsPath()
	app, err := New(cfg, Deps{JournalDir: t.TempDir()})
	if err != nil {
		t.Fatalf("New avec les vraies instructions : %v", err)
	}
	_ = app
}

// Consignes de la spec 011 : interruption, phrase complète, commentaire final bref.
func TestVoiceInstructionsCoverInterruptionRules(t *testing.T) {
	raw, err := os.ReadFile(realInstructionsPath())
	if err != nil {
		t.Fatalf("lecture des instructions : %v", err)
	}
	text := string(raw)
	for _, want := range []string{
		"Si l'utilisateur parle pendant que tu parles, même au milieu d'un commentaire, tais-toi aussitôt, écoute, et ne reprends pas la lecture sauf s'il le demande",
		"N'agis que quand la phrase de l'utilisateur est complète ; après une hésitation ou une phrase inachevée, attends la suite",
		"commentaire final",
		"moins de 600 caractères",
		"une phrase par surface",
	} {
		if !strings.Contains(text, want) {
			t.Errorf("instructions vocales : %q absent", want)
		}
	}
	// Garde-fou de taille : les consignes sont envoyées à chaque session.
	if n := utf8.RuneCountInString(text); n > 4000 {
		t.Errorf("instructions vocales : %d caractères, au plus 4000", n)
	}
}

// Spec 012 : la liste des principaux crashs se délègue comme le reste ; une vue
// indisponible est annoncée par l'orchestrateur, jamais refusée ni remplacée par le résumé
// d'une autre vue par le modèle vocal.
func TestVoiceInstructionsCoverCrashListAndUnavailableView(t *testing.T) {
	raw, err := os.ReadFile(realInstructionsPath())
	if err != nil {
		t.Fatalf("lecture des instructions : %v", err)
	}
	text := string(raw)
	for _, want := range []string{
		"la liste des principaux crashs",
		"Si l'orchestrateur indique qu'une vue demandée n'est pas disponible, dis-le tel quel",
		"ne la refuses pas toi-même",
		"ne relis jamais le résumé d'une autre vue comme réponse",
	} {
		if !strings.Contains(text, want) {
			t.Errorf("instructions vocales : %q absent", want)
		}
	}
	// Les règles de délégation existantes restent.
	if !strings.Contains(text, "délègue toujours") {
		t.Error("instructions vocales : règle de délégation perdue")
	}
}

// Spec 023, T14 (Q-97 tranchée option 2) : les instructions suivent le gabarit du guide
// « Live prompting » de gpt-live-1.1 (relevé le 2026-12-05, § Recommended prompt
// structure) : bloc d'identité sans libellé, puis libellés en texte brut, dans l'ordre,
// sans titre markdown ni forme réservée à gpt-live-1.
func TestVoiceInstructionsFollowGptLive11Template(t *testing.T) {
	raw, err := os.ReadFile(realInstructionsPath())
	if err != nil {
		t.Fatalf("lecture des instructions : %v", err)
	}
	text := string(raw)
	lines := strings.Split(text, "\n")
	labels := []string{
		"Backchannel policy:",
		"Interruption policy:",
		"Delegation policy:",
		"Backend tools:",
		"Delegate to the backend when:",
		"Do not delegate when:",
	}

	// Première ligne non vide : le bloc d'identité, sans libellé.
	for _, l := range lines {
		l = strings.TrimSpace(l)
		if l == "" {
			continue
		}
		if strings.HasSuffix(l, ":") {
			t.Errorf("première ligne : libellé %q au lieu du bloc d'identité", l)
		}
		for _, label := range labels {
			if strings.HasPrefix(l, label) {
				t.Errorf("première ligne : libellé %q au lieu du bloc d'identité", label)
			}
		}
		break
	}

	// Libellés en début de ligne, chacun une seule fois, dans l'ordre du guide.
	at := make([]int, len(labels))
	for i, label := range labels {
		at[i] = -1
		for j, l := range lines {
			if strings.HasPrefix(l, label) {
				if at[i] >= 0 {
					t.Errorf("libellé %q répété (lignes %d et %d)", label, at[i]+1, j+1)
					break
				}
				at[i] = j
			}
		}
		if at[i] < 0 {
			t.Errorf("libellé %q absent en début de ligne", label)
			continue
		}
		if i > 0 && at[i-1] >= 0 && at[i] <= at[i-1] {
			t.Errorf("libellé %q (ligne %d) avant %q (ligne %d)", label, at[i]+1, labels[i-1], at[i-1]+1)
		}
	}
	if d := at[2]; d >= 0 && strings.TrimSpace(lines[d]) != "Delegation policy:" {
		t.Errorf("« Delegation policy: » doit être seul sur sa ligne : %q", lines[d])
	}

	// Au moins une puce sous chacun des trois libellés de la politique de délégation.
	for i := 3; i < len(labels); i++ {
		if at[i] < 0 {
			continue
		}
		end := len(lines)
		if i+1 < len(labels) && at[i+1] > at[i] {
			end = at[i+1]
		}
		bullets := 0
		for _, l := range lines[at[i]+1 : end] {
			if strings.HasPrefix(l, "- ") {
				bullets++
			}
		}
		if bullets == 0 {
			t.Errorf("aucune puce « - » sous %q", labels[i])
		}
	}

	for j, l := range lines {
		if strings.HasPrefix(strings.TrimSpace(l), "#") {
			t.Errorf("titre markdown ligne %d : %q (le guide veut du texte brut)", j+1, l)
		}
	}
	if strings.Contains(text, "SpawnThinking") {
		t.Error("forme <|SpawnThinking|> réservée à gpt-live-1")
	}
}

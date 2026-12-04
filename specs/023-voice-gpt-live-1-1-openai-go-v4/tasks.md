# 023 — Tâches

Format : `- [ ] Txx [P?] <pile> — <tâche> · test d'abord : <test qui doit échouer>`. `[P]` = indépendante des autres tâches ouvertes. Une seule pile de code (Go) : pas de parallélisme. Fichiers partagés (`docker-compose.yaml`, `product/`, `specs/`) : session principale seulement.

## Gherkin
- [ ] T01 Go — test d'acceptation (build tag `acceptance`) `acceptance/voice_model_default_test.go` : « Étant donné `docker-compose.yaml`, alors le défaut de `VOICE_MODEL` est `gpt-live-1.1` » (lecture du fichier comme `overlap_helpers_test.go`) · test d'abord : rouge, valeur lue `gpt-live-1`. Aucun scénario Flutter : le comportement visible ne change pas (spec § Scénarios).

## TDD
- [ ] T10 Go — **caractérisation sous v3** dans `internal/adapter/openailive/provider_test.go` : (a) corps JSON complet de `POST /live` pour `VOICE_MODEL=gpt-live-1` puis `gpt-live-1.1` (mêmes clés, seule `session.model` diffère ; délégation `client` avec et sans `acknowledgement_delay_ms`) ; (b) trames sideband sortantes `session.commentary.append` et `session.instructions.append` (`delegation_id: null`). Verts dès l'écriture : prouver par mutation (changer une valeur de l'adaptateur → rouge), consigner dans `status.md`.
- [ ] T11 Go — **montée `openai-go` v4.2.0** · test d'abord : un `Provider` construit **sans** l'option de test avec `BaseURL` `http://127.0.0.1:<port>` échoue à `CreateSession` et le faux serveur ne reçoit **aucune** requête (rouge sous v3). Puis : `go get github.com/openai/openai-go/v4@v4.2.0`, imports `/v3` → `/v4`, `go mod tidy` (plus aucun `openai-go/v3` dans `go.mod`/`go.sum`), champ non exporté + `export_test.go` qui ajoute `option.WithUnsafeAllowHTTP()` pour les faux serveurs. T10 et tous les tests existants verts **sans assertion retirée ni modifiée** ; toute différence de JSON est expliquée dans `status.md`.
- [ ] T12 Config (session principale) — `docker-compose.yaml` : `VOICE_MODEL: ${VOICE_MODEL:-gpt-live-1.1}` · test d'abord : T01 rouge → vert.
- [ ] T13 Docs (session principale) — PDR **contrainte** (`product-decide` § 0 bis) : `gpt-live-1.1` par défaut (dépréciation officielle de `gpt-live-1` + pdr-0012) et `openai-go` v4.2.0 (complète pdr-0047/pdr-0094) ; `product/architecture/stack.md`, `backend.md` (ligne `out.LiveProvider`, `voice-session`), `security.md` (HTTPS exigé, option de test) via `product-curate` ; notes `knowledge/` corrigées si un fait diffère (`kb-curate`).

## Conditionnelle (selon Q-97, décision du porteur)
- [ ] T14 Docs/Go — seulement si Q-97 est tranchée « option 2 » : restructurer `backend/orchestrator/config/voice-instructions.fr.md` selon le gabarit `gpt-live-1.1` sans changer les règles · test d'abord : `voice_instructions_test.go` / `voice_instructions_guard_test.go` exigent les sections attendues (rouge), règles existantes gardées. Si Q-97 est tranchée « option 1 » : tâche abandonnée.

## Clôture
- [ ] T90 `tools/loop/gate.sh --full` vert
- [ ] T91 Revue architect-reviewer + refactorisations
- [ ] T92 Vérification : `gate.sh --full`, `app-smoke.sh`, essai réel unique (si Q-97 tranchée et `openai-budget.sh check` OK) ; Q-xx non bloquante sur `VOICE_OVERLAP_*` / `VOICE_RECOVERY_WINDOW` ; nouveautés Live non adoptées listées dans `progress.md` ; fusion et `publish.sh`

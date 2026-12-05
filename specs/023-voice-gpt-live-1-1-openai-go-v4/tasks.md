# 023 — Tâches

Format : `- [ ] Txx [P?] <pile> — <tâche> · test d'abord : <test qui doit échouer>`. `[P]` = indépendante des autres tâches ouvertes. Une seule pile de code (Go) : pas de parallélisme. Fichiers partagés (`docker-compose.yaml`, `product/`, `specs/`) : session principale seulement. Amendées après la revue du plan (P1 à P8, `status.md`).

## Acceptation (contrôle de configuration ; aucun scénario Gherkin nouveau, revue P8)
- [x] T01 Go — `acceptance/voice_model_default_test.go` (build tag `acceptance`) : le défaut de `VOICE_MODEL` lu dans `docker-compose.yaml` est `gpt-live-1.1`. Généraliser `composeVarRe` (`overlap_helpers_test.go:245`) en une fonction partagée `composeDefault(t, name)`, sans changer le comportement des tests `VOICE_OVERLAP_*` · test d'abord : rouge, valeur lue `gpt-live-1`. Aucun scénario Flutter : le comportement visible ne change pas.

## TDD
- [x] T10 Go — **caractérisation sous v3** (`internal/adapter/openailive/provider_test.go`, revue P1 et P2). Chaque corps ou trame est décodé en entier et comparé par `reflect.DeepEqual` à un littéral de référence :
  - (a) `POST /live/sessions` avec `gpt-live-1` puis `gpt-live-1.1`, avec et sans `acknowledgement_delay_ms` (valeur 0 comprise) ;
  - (b) `POST /live/sessions/{id}/hangup`, corps vide ;
  - (c) chemin de l'attache `/live/sessions/{id}/attach`, sans requête ;
  - (d) trames `session.commentary.append` (`delegation_id` en chaîne, puis nul), `session.instructions.append` et `session.close` (`event_id: orchestrator-close`) ;
  - (e) décodage d'une réponse de création complète et réaliste (champs en plus, nombres).
  - Ajouter un compteur d'appels du faux serveur (`== 1`) à `TestCreateSessionErrorHidesKey` et `TestHangupErrorDoesNotLeakKey` (assertion ajoutée, aucune retirée).
  - Verts dès l'écriture : preuve par mutation (changer une valeur **et** ajouter un champ, par exemple un booléen facultatif, à la configuration → rouge), consignée dans `status.md`.
- [x] T11 Go — **montée `openai-go` v4.2.0** · test d'abord (rouge sous v3) : pour `CreateSession`, `Hangup` et `Sideband` (`ws://`), un `Provider` construit **sans** l'option de test avec une base `http://127.0.0.1:<port>` renvoie une erreur non nulle, le faux serveur reçoit **0** requête, et la clé n'apparaît pas dans `err.Error()`. Puis :
  - `go get github.com/openai/openai-go/v4@v4.2.0`, imports `/v3` → `/v4`, `go mod tidy` ;
  - champ non exporté `allowLoopbackHTTP` dans `Options`, `option.WithUnsafeAllowHTTP()` dans `New` sous ce seul drapeau ; `export_test.go` (`package openailive`) avec `AllowLoopbackHTTPForTest(o Options) Options` ; `testOptions` l'utilise ;
  - contrôles : `grep -c openai-go/v3 go.mod go.sum` = 0 ; `go list -deps ./cmd/orchestrator | grep -c aws` = 0 ; versions indirectes modifiées consignées dans `status.md` ;
  - T10 et tous les tests existants verts **sans assertion retirée ni modifiée**.
- [x] T15 Go — **observabilité de l'essai réel** (revue P6) : `translate` (`sideband.go:327`) journalise en `Debug` (passé en `Info` par la revue de code R1) le seul `type` d'une trame inconnue, une fois par type et par session, jamais la charge utile · test d'abord (modèle `TestEmptyDelegationIDIgnored`) : deux trames `{"type":"session.unknown_x", …}` donnent exactement une ligne DEBUG portant ce type et sans le contenu de la trame.
- [x] T12 Config (session principale) — `docker-compose.yaml` : `VOICE_MODEL: ${VOICE_MODEL:-gpt-live-1.1}` ; `.env.template` inchangé · test d'abord : T01 rouge → vert.
- [x] T13 Docs (session principale, revue P5) :
  - `product-decide` : **pdr-0097 contrainte** (§ 0 bis) — `gpt-live-1.1` par défaut (dépréciation officielle de `gpt-live-1`) ; remplace le choix du modèle de pdr-0012 (le fournisseur OpenAI ne change pas) ; note le repli `VOICE_MODEL=gpt-live-1` (servi jusqu'au 2027-06-01) et, si l'essai réel n'a pas eu lieu, que `main` porte ce défaut sans validation réelle ;
  - `openai-go` v4.2.0 : ligne d'historique dans pdr-0094 (ligne 41) ou PDR qui la remplace, avec les effets de `go mod tidy` ;
  - `product-curate` : `architecture/stack.md:58`, `backend.md:34` (et ligne `voice-session`), `agents-protocols.md:99`, `security.md` (HTTPS exigé par la v4, option de test non exportée ; le SDK lit `OPENAI_BASE_URL` et `OPENAI_CUSTOM_HEADERS` dans l'environnement du conteneur, comme en v3 ; une base `http://` y est refusée) ;
  - `kb-curate` : [ma-openai-go-v4-migration] précise que « HTTPS garde le client HTTP configuré » (`option/unsafe_http.go`) ; autres notes si un fait diffère.

- [x] T16 Go — **découvert par `gate --full`** (`.omc/state/loop/gates/20261205-003704-full.log`) : `internal/bootstrap/voice_instructions_guard_test.go` (build tag `acceptance`), `TestG02_RealInstructionsReachTheProvider`, appelle `newOpenAI` avec `OPENAI_BASE_URL` = faux serveur `http://127.0.0.1` ; la v4 refuse (`openai: authenticated requests require HTTPS…`), comme voulu en production. Corriger **le test, pas la règle** : extraire de `newOpenAI` une fonction pure `liveOptions(cfg, logger) (openailive.Options, error)` (lecture du fichier d'instructions comprise) ; G-02 prouve que `Options.Instructions` est le fichier tel quel et porte la consigne de silence (mêmes deux assertions), et le transport de `Options.Instructions` vers `session.instructions` reste prouvé par la caractérisation T10 (a) de `openailive`, à citer dans le commentaire du test. Aucune option HTTP exportée, aucune variable d'environnement ajoutée · test d'abord : G-02 réécrit rouge tant que `liveOptions` n'existe pas (assertion, pas compilation : coquille d'abord), puis vert ; `go test -tags acceptance ./...` vert.

## Conditionnelle (selon Q-97, décision du porteur)
- [x] T14 Docs/Go — seulement si Q-97 est tranchée « option 2 » (tranchée option 2 par le porteur le 2026-12-05) : restructurer `backend/orchestrator/config/voice-instructions.fr.md` selon le gabarit `gpt-live-1.1` sans changer les règles · test d'abord : `voice_instructions_test.go` / `voice_instructions_guard_test.go` exigent les sections attendues (rouge), règles existantes gardées. Si Q-97 est tranchée « option 1 » : tâche abandonnée.

## Clôture
- [x] T90 `tools/loop/gate.sh --full` vert
- [x] T91 Revue architect-reviewer + refactorisations
- [x] T92 Vérification (gate, app-smoke, Q-99, nouveautés listées, fusion ; **essai réel en attente de Q-97**, à faire avant la publication de 025) — `gate.sh --full`, `app-smoke.sh`, essai réel unique si Q-97 est tranchée et `openai-budget.sh check` OK (observations : session `gpt-live-1.1`, première réponse audio, une délégation jusqu'à une surface, « Stop », types sideband inconnus journalisés). Sinon : « Terminée ⚠️ (essai réel en attente de Q-97 ; dette 021 : Flutter 3.50.1 et flutter_webrtc 1.7.0 jamais essayés en réel) », essai obligatoire avant la publication de 025. Q-xx non bloquante sur `VOICE_OVERLAP_*` / `VOICE_RECOVERY_WINDOW` ; nouveautés Live non adoptées listées dans `progress.md` ; fusion et `publish.sh`.

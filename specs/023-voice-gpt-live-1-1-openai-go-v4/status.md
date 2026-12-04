# 023 — État

- **Étape** : TDD
- **Tentatives** : 0/3
- **Tâche en cours** : T13 (product-steward, docs)
- **Fichiers touchés** (tâche en cours) : product/ (pdr-0097, pdr-0094, pdr-0012, architecture/, decisions/index.yaml, roadmap/), knowledge/multi-agent/backend/openai-go-v4-migration.md
- **Branche** : feat/023-voice-gpt-live-1-1-openai-go-v4
- **Backlog** : après le talk (pdr-0092)
- **Dépend de** : 021
- **Mis à jour** : 2026-12-05

## Journal
| Date | Étape | Fait | Preuve (journal gate.sh, capture) |
|---|---|---|---|
| 2026-12-04 | — | `spec.md` rédigée hors boucle par l'assistant à la demande du porteur, à partir du relevé `specs/020-post-talk-knowledge-refresh/research.md` | — |
| 2026-12-05 | Définir | `plan.md` et `tasks.md` écrits. Constat : `openai-go/v3` n'est importé que par `openailive/provider.go` et `sideband.go` ; le compositeur (`openaitext`) est en HTTP brut, hors SDK ; aucun type de délégation renommé par la v4 n'est utilisé ; seul risque concret : HTTPS exigé, faux serveurs de test en `http://127.0.0.1`. Cible : v4.2.0. Essai réel suspendu à Q-97 (porteur) | — |
| 2026-12-05 | Revue du plan | `architect-reviewer` (mode PLAN) : **À AMENDER**, sans bloquant ; P1 à P8 intégrés dans `plan.md`, `tasks.md` et le critère d'acceptation de `spec.md` (essai réel « en attente de Q-97 ») | rapport ci-dessous |
| 2026-12-05 | Gherkin (acceptation) | T01 : `acceptance/voice_model_default_test.go` (défaut `VOICE_MODEL` du compose = `gpt-live-1.1`) et `composeDefault`/`readCompose`/`parseComposeDefaults` partagés dans `overlap_helpers_test.go` (comportement `VOICE_OVERLAP_*` inchangé, aucune assertion retirée). **Rouge pour la bonne raison** : `voice_model_default_test.go:13: défaut de VOICE_MODEL dans docker-compose.yaml = "gpt-live-1", attendu "gpt-live-1.1"` ; seul test rouge de la suite d'acceptation complète (143,8 s). Passera au vert avec T12 | `gate --unit go` vert : `.omc/state/loop/gates/20261205-001653-unit-go.log` |
| 2026-12-05 | TDD | T10 : caractérisation sous v3.90.0 (`provider_characterization_test.go`) — corps entiers comparés par `reflect.DeepEqual` : (a) `POST /live/sessions` × `gpt-live-1`/`gpt-live-1.1` × délai d'accusé absent/1500/0 ; (b) hangup, corps vide ; (c) attache `GET …/attach`, une seule requête ; (d) 4 trames sortantes (commentary avec `delegation_id` chaîne puis nul, instructions, `session.close`/`orchestrator-close`) ; (e) décodage d'une réponse réaliste. Compteur `== 1` ajouté aux deux tests de fuite de clé (aucune assertion retirée ; `createSessionBody` réutilise le nouvel helper). **Mutations** (toutes rouges, puis annulées, diff de `provider.go`/`sideband.go` vide) : voix modifiée, **ajout** `Store=false` (`"store":false` en plus), `event_id` de close, préfixe `gi-`, modèle en dur, `TrimSpace` de l'answer SDP, `DelegationID` nul retiré | `go test -race` vert ; `gate --unit go` vert : `.omc/state/loop/gates/20261205-002429-unit-go.log` |
| 2026-12-05 | TDD | T11 : `openai-go` v3.90.0 → **v4.2.0**. Test d'abord `provider_https_test.go` (`TestProductionRefusesPlainHTTP`, CreateSession/Hangup/Sideband sans l'option de test vers `http://127.0.0.1`) **rouge sous v3** : `provider_https_test.go:72: le faux serveur a reçu 1 requête(s), 0 attendue` (×3) ; vert sous v4 (erreur, 0 requête, clé absente). Imports `/v4` (simple remplacement), champ non exporté `allowLoopbackHTTP` + `export_test.go` (`AllowLoopbackHTTPForTest`), seul site `WithUnsafeAllowHTTP` : `provider.go:139` sous ce drapeau. Tests existants et T10 verts **sans assertion touchée** (diff des tests : `testOptions` seulement). `go mod tidy` : indirectes `tidwall/gjson` 1.19.0 → 1.20.6, `tidwall/pretty` 1.2.1 → 1.3.0 ; `go.sum` 34 → 62 lignes ; `openai-go/v3` absent de `go.mod`/`go.sum`/`backend` ; 0 paquet `aws` lié au binaire. `go test -race ./...` vert ; acceptation : seul T01 rouge (attendu jusqu'à T12) | `gate --unit go` vert : `.omc/state/loop/gates/20261205-002840-unit-go.log` |
| 2026-12-05 | TDD | T12 (session principale) : `docker-compose.yaml` `VOICE_MODEL: ${VOICE_MODEL:-gpt-live-1.1}` ; `.env.template` inchangé. T01 passe du rouge au vert (`go test -tags acceptance -run 'VoiceModel\|ComposeDefaults\|ComposeOverlap' ./acceptance/` : ok) | `gate --unit go` vert : `.omc/state/loop/gates/20261205-003143-unit-go.log` |
| 2026-12-05 | TDD | T15 : une trame sideband de type inconnu donne **une** ligne `Debug` « événement sideband inconnu ignoré » (`type` seul, jamais la charge utile), une fois par type et par session (`unknownSeen` porté par l'instance), 32 types au plus, type tronqué à 64 octets ; liste `knownFrameTypes` commentée (traduits, routés, `session.input_audio.append` volontairement ignoré ; `session.paused`/`resumed` volontairement non listés) ; une trame est maintenant décodée une seule fois. Test d'abord **rouge** : `sideband_unknown_test.go:55: une ligne « inconnu » attendue, journal = ""` (et :95, :112). Tests existants, T10 et T11 verts sans retouche. **Point pour la revue de code** : `cmd/orchestrator/main.go:23` crée le logger au niveau Info par défaut, donc ces lignes `Debug` seront invisibles pendant l'essai réel sans réglage du niveau ; et une trame `error` sans commande liée reste ignorée sans trace | `go test -race` vert ; `gate --unit go` vert : `.omc/state/loop/gates/20261205-003440-unit-go.log` |

## Revue d'architecte
<!-- Verdict et R1…Rn ; cocher celles appliquées. -->

### Revue du plan (2026-12-05) — VERDICT PLAN : À AMENDER (aucun bloquant)
Confinement à l'adaptateur confirmé ; migration essayée par la revue sur une copie jetable (hors dépôt) : remplacement `/v3` → `/v4` qui compile, aucun port changé ; corps et trames émis identiques v3.90.0 / v4.2.0, en-têtes différents seulement par `User-Agent` et `X-Stainless-Package-Version`.
- [x] P1 [important] Caractérisation par `reflect.DeepEqual` sur corps entiers (création `POST /live/sessions`, hangup, attache, trames commentary/instructions/close, décodage de réponse) ; mutation par ajout de champ → T10, plan § Contrats
- [x] P2 [important] Compteur d'appels dans les deux tests de fuite de clé ; test rouge de T11 sur `CreateSession`, `Hangup`, `Sideband` (0 requête, clé absente) → T10, T11
- [x] P3 [important] Option de test : champ non exporté dans `Options` + `export_test.go` ; option TLS écartée et justifiée ; lecture du point 4 de la spec → plan § Contrats
- [x] P4 [important] Q-97 remontée dès maintenant ; critère d'acceptation amendé ; intitulé « Terminée ⚠️ … » et essai obligatoire avant 025 ; défaut non validé et repli `VOICE_MODEL=gpt-live-1` notés → plan § Essai réel, spec, T13, T92
- [x] P5 [important] pdr-0097 (modèle, remplace le choix de modèle de pdr-0012) ; historique de pdr-0094 (SDK) ; `agents-protocols.md:99` ; `security.md` (`OPENAI_BASE_URL`, `OPENAI_CUSTOM_HEADERS`) ; note KB « HTTPS garde le client HTTP » → T13
- [x] P6 [important] Journal `Debug` du type des trames sideband inconnues → T15
- [x] P7 [mineur] Effets de `go mod tidy` (go.sum 34 → 62 lignes, `bedrock`/aws non lié au binaire, `gjson` 1.20.6, `pretty` 1.3.0) et contrôles grep → T11, plan § Risques
- [x] P8 [mineur] T01 sous « Acceptation » ; `composeDefault(t, name)` partagé ; `.env.template` inchangé → T01, plan § Constat


## Questions pour le porteur
<!-- Q-xx créées : ce qui est bloqué, ce qui continue. -->
- **[Q-97](../../product/roadmap/open-questions.md)** (ouverte, porteur) : restructurer les instructions vocales selon le gabarit `gpt-live-1.1` avant l'unique essai payant ? Reco assistant : option 2. **Bloque seulement l'essai réel** de la Vérification ; T01 à T15 avancent sans elle. Si elle reste ouverte : clôture « Terminée ⚠️ », essai obligatoire avant la publication de 025.

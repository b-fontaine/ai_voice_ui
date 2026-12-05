# 024 — État

- **Étape** : TDD
- **Tentatives** : 1/3
- **Tâche en cours** : T20 (T13 prêt, non committé : part avec T20, P6)
- **Fichiers touchés** (tâche en cours) : T13 : `backend/check-compose.sh`, `docker-compose.yaml`, `tools/demo/run.sh` ; T20 : `packages/entities/catalog/**`, `apps/genesis_canvas/test/app/genesis_config_test.dart`
- **Branche** : feat/024-a2ui-v1-0-wire
- **Backlog** : après le talk (pdr-0092)
- **Dépend de** : 022
- **Mis à jour** : 2026-12-05

## Journal
| Date | Étape | Fait | Preuve (journal gate.sh, capture) |
|---|---|---|---|
| 2026-12-05 | TDD (T11) | Go agents : `kit.A2UIVersion = "1.0"` reliée au `protocolVersion` du contrat v2 (test) ; `SurfaceMessages`/`SurfaceSkeleton` en `"1.0"` et `data: {"@path"}` ; décision de Livraison en v1.0 ; carte : extension `…/a2ui/v1.0` (format des parts inchangé) ; utilitaire `internal/contracttest` (fin du chemin `v1` codé en dur). **Rouge d'abord** : `TestQualityMessagesMatchFixtures` (`data:map[path:/kpi] version:v0.9`, attendu `@path`/`1.0`), `TestAgentCard`, `TestA2UIVersionIsTheContractProtocolVersion`. T02 agents vert ; `grep v0.9 backend/agents` = 0 | `.omc/state/loop/gates/20261205-014726-unit-go.log` |
| 2026-12-05 | TDD (T10) | `contracts/a2ui/genesis/v2/` généré par script (scratchpad `t10/gen_v2.py`) : seules `version` et la valeur de `data` changent ; contrôle par transformation inverse : les 31 `.jsonl` v2 redonnent v1 octet pour octet ; `catalog.json` : `version: v2`, `protocolVersion: 1.0`, 6 liaisons `@path` (les `dataModel.path` inchangés) ; 8 fixtures négatives nouvelles (P1, P5) et `expected.json` (21 entrées) ; `too_large.jsonl` = 66 091 octets ; `README.md` (clés fermées) ; `v1/` intact | `git status contracts/a2ui/genesis/v1` vide |
| 2026-12-05 | Gherkin (T01) | Flutter : `test/acceptance/fil_a2ui_v1.feature` (W-01 à W-04) et `moteur_a2ui.feature` (E-01 réécrit, E-02 en v1.0), `support/wire_harness.dart`, 10 steps, `harness.dart` (`errorSink`). **Rouge attendu** (137 verts, exactement 6 rouges) : W-01 8 messages v0.9 retenus (`genesis/v1`, `path`) ; W-02 `Rejeu impossible : Unable to load asset` (même suite vérifiée verte sur `act1-replay`) ; W-03 `bad_version` au lieu de `bad_catalog` ; W-04 et E-02 `bad_version` au lieu de `bad_operation` ; E-01 surface `kpi` affichée. **Choix (pdr-0062, détail d'interface)** : le panneau retire la clé `version` (`ProtocolFeedBloc._compactJson`) ; la spec exclut tout changement visuel, donc W-01 lit la version par le `catalogId` v2 et la clé `@path` ; aucun affichage de la version ajouté | `.omc/state/loop/gates/20261205-014144-unit-flutter.log` |
| 2026-12-05 | Gherkin (T02) | Go : `agents/acceptance/a2ui_v1_wire_test.go` (acte 1 des trois agents et décision de Livraison en `"1.0"`, `data: {"@path"}`) et `orchestrator/acceptance/orchestrate_a2ui_version_test.go` (B3ter : `v0.9` refusé `bad_version`, compensation `deleteSurface` 1.0, flux 1.0 relayé) ; helper `startDelegatingAppLogged`. **Rouge attendu** : `version = v0.9, attendu "1.0"`, `data = map[path:/kpi]` ; `message A2UI v0.9 relayé` ; `bad_version: version attendue v0.9` sur le flux 1.0. À T14 : `genesisCatalogID` des deux paquets d'acceptation → `…/genesis/v2` | `.omc/state/loop/gates/20261205-013819-unit-go.log` |
| 2026-12-05 | Revue du plan | `architect-reviewer` (Opus, mode PLAN) : **À AMENDER**, 3 bloquants (P1 à P3) ; P1 à P8 intégrés dans `plan.md`, `tasks.md` et la règle 1 de `spec.md` (C2) | verdict ci-dessous |
| 2026-12-05 | Définir | `plan.md` et `tasks.md` écrits. Constats : fil minimal (une seule liaison `data`) ; le compositeur LLM produit un plan interne, donc **aucune clé `@` en mode strict** (risque principal de la règle 4 écarté, aucun essai payant) ; `a2ui_core` 0.10.0 exige un catalogue par version. Choix contraints C1 à C5 (`plan.md`) : id `…/genesis/v2` (pdr-0055) ; **pas de variable `A2UI_PROTOCOL_VERSION`** (amende la règle 1 de la spec) ; client direct `"1.0"` seul, scénario embarqué v0.9 admis ; scénarios embarqués régénérés en v1.0 + `act1-replay-v09` ; E-01 de 022 remplacé par W-02 | commit Définir |
| 2026-12-04 | — | `spec.md` rédigée hors boucle par l'assistant à la demande du porteur, à partir du relevé `specs/020-post-talk-knowledge-refresh/research.md` | — |

## Revue d'architecte

### Revue du plan (2026-12-05) — VERDICT PLAN : À AMENDER
- [x] **P1 [bloquant]** En v1.0, `createSurface` admet `components`, `dataModel`, `metadata` (`a2ui_core` `messages.dart:195`, appliqués par `processor.dart:1123-1210`) ; aucun des deux validateurs ne ferme les clés du corps → contournement de la liste blanche, des plafonds, de pdr-0065 (`dataModel`) et du registre. `updateDataModel` sans `value` accepté par Go, refusé par Dart en 1.0. → clés fermées par opération, `value` obligatoire ; 6 fixtures `v2/invalid/` (T10, T12, T20) ; commentaire de `a2ui-engine-022.feature` corrigé (T00).
- [x] **P2 [bloquant]** « Rejeu de l'acte 4 en politique directe » faux en mode scénario (`genesis_canvas_page.dart:612-660`, `GENESIS_REPLAY_AT`) : un journal v0.9 serait refusé au rejeu. → `A2uiWirePolicy` scellée qui suit la source (`live` / `recorded`), verrou au premier message de version admise, `reset()` déverrouille ; compensations à la version verrouillée (C3, T23, T24).
- [x] **P3 [bloquant]** `A2uiReplaySource` (`a2ui_replay_source.dart:95`) décode chaque ligne : un défaut `"1.0"` casse `act1-replay-v09`. → versions admises par constructeur (source et `ScenarioPlayer`), fichier mixte → `A2uiReplayFormatException` (T21).
- [x] **P4** `GenesisEngine` à catalogue unique, page qui dérive `catalogId` de `catalog.id`, Widgetbook ; `protocolVersion` obligatoire ; `@path` résolu seulement si le schéma le déclare → items par version sur `CommonSchemasV1.dataBinding`, test `clear()` v0.9 (T22, T24, T25).
- [x] **P5** `bad_property_literal_binding` est un nom de fixture, le code est `bad_property` ; fixture `bad_property_v09_binding` ; parité Dart paramétrée (v2 + passe v1) (T10, T12, T20).
- [x] **P6** `check-compose.sh` ne vérifie que l'ancre : contrôle « défaut finit par `/v2` » ; couplage avec A5e (`genesis_config_test.dart:108`) → T13 et T20 dans le même commit ; `tools/demo/run.sh:19` (T13).
- [x] **P7** C2 acceptable mais spec à amender (fait) ; constantes reliées au contrat par test ; utilitaire de chemin du contrat dans ~14 tests Go ; ~35 tests Flutter à `'v0.9'` → constructeur commun dès T23/T24.
- [x] **P8** Extension A2A v1.0 : garder notre format de part, changer URI et carte, binding en tableau listé comme non adopté (T11, T80) ; PDR qui remplace pdr-0096 D1 **et D6** ; reconfirmations pdr-0053 et pdr-0096 ; `docs/` (T80).
Réponses : C2 acceptable (propriété du format, pas un réglage de déploiement) ; un catalogue par version vérifié (`processor.dart:1250-1268`, `semver.dart:128-150`) ; `sendDataModel` valide en 1.0 ; `too_large.jsonl` reste > 64 Kio ; journal JSONL du backend indépendant de la version.

## Questions pour le porteur
<!-- Q-xx créées : ce qui est bloqué, ce qui continue. -->

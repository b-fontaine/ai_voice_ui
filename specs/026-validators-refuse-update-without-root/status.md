# 026 — État

- **Étape** : Terminée
- **Tentatives** : 0/3
- **Tâche en cours** : —
- **Fichiers touchés** (tâche en cours) : —
- **Branche** : feat/026-validators-refuse-update-without-root
- **Backlog** : après le talk (pdr-0101)
- **Mis à jour** : 2026-12-06

## Journal
| Date | Étape | Fait | Preuve (journal gate.sh, capture) |
|---|---|---|---|
| 2026-12-06 | Clôture | R3 appliquée (`agents-protocols`, `frontend-screen`, `backend`, `app-channel-contract`, `quality`, historiques de pdr-0096, pdr-0101, pdr-0102, backlog, roadmap, index ; note `knowledge/` du mode `strict`) ; `product_lint` et `kb_lint` à 0 erreur ; fusion sur `loop` et `publish.sh` | `.omc/state/loop/gates/20261206-113513-full.log` |
| 2026-12-06 | Vérification | `gate --full` vert sur arbre propre (70 contrôles, code identique à HEAD, seuls des fichiers `specs/` ont changé depuis) ; `app-smoke.sh` code 0, capture de l'acte 1 ouverte : quatre surfaces (KeyIndicator, TrendChart, ReviewSentiment, ReleaseChecklist), « Flux A2UI · LIVE 12 messages », aucun refus ni erreur, conforme à la spec (aucune régression : tous les `updateComponents` du rejeu portent `root`) | `.omc/state/loop/gates/20261206-113513-full.log` ; `.omc/state/loop/snapshots/20261206-114006-act1-replay.png` |
| 2026-12-06 | Refactorisation | R1, R2, R4 à R8 appliquées en deux lots (Go `267c777` : test sans objet supprimé, table de priorité, parenthèses ; Flutter `db1dea4` : contrôle générique des cellules, raison « not reachable from 'root' » fixée, retrait prouvé et `rejectionCode`, table de priorité Dart à 7 cas — `bad_children` inatteignable côté Dart, `bad_property` le devance —, doc des codes). R3 (docs) reportée à la Clôture. `gate --full` : 70 contrôles, vert. | `.omc/state/loop/gates/20261206-113513-full.log` (unit go : `20261206-113042-unit-go.log` ; unit flutter : `20261206-113342-unit-flutter.log`) |
| 2026-12-06 | Revue | `architect-reviewer` (Opus, mode CODE) : À REFACTORISER (R1 à R8, voir ci-dessous) ; prochaine : Refactorisation en deux lots (Go : R2, R6, R8 ; Flutter : R1, R4, R5, R6, R7), R3 en clôture | rapport collé ci-dessous |
| 2026-12-06 | TDD | T10 (fixtures `update_without_root` v1 et v2, `expected.json`, `known` de backend_fakes), T11 (Go : `CodeMissingRoot`, `RootPresent` retiré, 5 tests unitaires), T12 (Dart : `ValidationCodes.missingRoot`, contrôle sans état avant `decodable`/`unknown_surface`/`component_cap`, 7 tests, plafond réécrit), T13 (aucun exemple, journal ni composeur refusé : suites existantes vertes), T14 (2 tests de page réécrits sur un composant orphelin + cas sans `root` : `[accepté, refusé]`, aucune ligne du moteur, surface retirée). Rouges observés avant le code : parité Go `obtenu <nil>`, parité Dart v1/v2 `Expected rejected(missing_root), Actual accepted`, 5 unitaires Go `*ValidationError attendue, obtenu <nil>`, 7 unitaires Dart. T14 : caractérisation (verte d'emblée grâce à T12). RT-01 et `TestB3quater` verts. `gate --full` : 70 contrôles, vert. Commits `f6598dd`, `ef86580`. | `.omc/state/loop/gates/20261206-111926-full.log` (unit go : `20261206-111336-unit-go.log` ; unit flutter : `20261206-111737-unit-flutter.log`) |
| 2026-12-06 | Gherkin | T01 (Flutter, `apps/genesis_canvas/test/acceptance/validateur_root.feature`, 2 scénarios) : RT-01 rouge pour la bonne raison — `Délai de 10000 ms dépassé : le panneau protocole doit marquer un message « refusé »` (le validateur accepte, le moteur refuse : `Erreur du moteur A2UI … Missing root component`) ; RT-02 vert d'emblée (caractérisation). T02 (Go, `TestB3quater_UpdateWithoutRootIsRefusedAndCompensated`) rouge : `troisième message a2ui = map[updateComponents…], attendu un deleteSurface "1.0" (l'updateComponents sans root a été accepté)`. Le panneau n'a pas de marque « accepté » : le step `le panneau protocole affiche un message {'accepté'}` lit `ProtocolEntry.accepted` (aucun changement d'UI). | `.omc/state/loop/gates/20261206-110752-unit-go.log`, `.omc/state/loop/gates/20261206-110934-unit-flutter.log` |
| 2026-12-06 | Revue du plan | `architect-reviewer` (Opus, mode PLAN) : À AMENDER (P1 à P8), amendements intégrés ; prochaine : Gherkin | rapport collé ci-dessous |
| 2026-12-06 | Définir | `spec.md`, `plan.md`, `tasks.md` écrits ; PDR-0102 (condition « chaque `updateComponents` », code `missing_root`, tranché par l'assistant, pdr-0062), feature `a2ui-validator-root-026.feature` et index confiés à `product-steward` | — |

## Revue d'architecte
**Revue du code (mode CODE, `architect-reviewer`, Opus) : À REFACTORISER** — 0 bloquante, 3 importantes, 5 mineures ; conforme à pdr-0102 D1 à D5 et identique dans les deux piles (ordre des contrôles, détail fixe sans valeur reçue, aucune référence morte à `RootPresent`). Le moteur strict refuse bien l'orphelin pour « Component 'orphelin' is not reachable from 'root' » (`validation_config.dart:93`, `component_graph.dart:484-488`, sonde hors dépôt). Aucun conflit avec une décision.
- [x] R1 (importante, Flutter) `step/aucune_surface_nest_affichee.dart` : contrôle générique des clés `surface-*`/`skeleton-*` (la surface de RT-01 est `crashes`)
- [x] R2 (importante, Go) `validator_root_test.go` `TestMissingRootRefusalIsNotCountedInMessageCap` : test sans objet (validateur et registre non reliés), à supprimer ; garantie structurelle notée au plan (`relay` n'appelle `Apply` que si `Validate` réussit ; `TestB3quater` le prouve)
- [x] R3 (importante, docs, appliquée à la Clôture, T92 : `product-steward` pour `product/`, note `knowledge/genui/migration/to-a2ui-packages.md` corrigée) `agents-protocols.md:138`, `frontend-screen.md:40` : exemple « sans root » → composant orphelin ; ligne d'Historique datée dans pdr-0096 ; `knowledge/…/to-a2ui-packages.md:51` via `kb-curate`
- [x] R4 (mineure, Flutter) `genesis_canvas_page_engine_refusal_test.dart:102`, `genesis_canvas_page_test.dart:240` : `contains("not reachable from 'root'")`
- [x] R5 (mineure, Flutter) cas « sans root » : squelette présent avant le refus (retrait prouvé) et `rejectionCode == 'missing_root'`
- [x] R6 (mineure, Go et Flutter) tableau de priorité identique dans les deux piles (un lot sans `root` par code D3 atteignable)
- [x] R7 (mineure, Flutter) `validated_envelope.dart:3` : doc « sous-ensemble fermé des codes Go, sans les règles serveur »
- [x] R8 (mineure, Go) `genesis_fixtures_test.go:167` : parenthèses superflues
- À signaler, hors diff, préexistant (022) : `EngineErrorWatcher` recopie le message du moteur, qui contient un id de composant reçu ; la règle « jamais le contenu » de `frontend-screen.md:40` vise les refus du validateur. À examiner à part (pas de refactorisation ici).

**Revue du plan (mode PLAN, `architect-reviewer`, Opus) : À AMENDER** — 1 bloquant, 5 importants, 2 mineurs ; tous intégrés dans `plan.md`, `tasks.md`, `spec.md` et le `.feature`.
- [x] P1 (bloquant) trois tests existants rouges avec le contrôle : réécrits (T12 `component_cap`, T14 refus du moteur seul par composant orphelin, cas sans `root`)
- [x] P2 `testing/backend_fakes/test/contract_invalid_fixtures_test.dart` : `missing_root` dans `known` (T10)
- [x] P3 critère de parité précisé (v2 : Go, Dart, backend_fakes ; v1 : Dart seul) ; contenu des fixtures fixé
- [x] P4 T02 sur le modèle `TestB3ter_V09AfterV10SurfaceIsCompensated` ; commentaire du `.feature` corrigé (le registre ne refuse rien)
- [x] P5 ordre face aux codes à état écrit au plan (sans état, avant `unknown_surface`/`component_cap`/`message_cap`) ; test par pile
- [x] P6 `Operation.RootPresent` retiré, 3 sites de test adaptés
- [x] P7 RT-02 : « aucun message n'est refusé » ajouté ; RT-01 couvert par T14 (b)
- [x] P8 clôture documentaire listée (T92)

## Questions pour le porteur
Aucune. À signaler sans bloquer : pdr-0102 (condition et code de refus).

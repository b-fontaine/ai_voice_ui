# 026 — Plan technique

## Où
| Pile | Paquet / module | Couche ou slice | Fichiers créés ou modifiés |
|---|---|---|---|
| Contrat | `contracts/a2ui/genesis/v2/invalid/`, `v1/invalid/` | fixtures | `update_without_root.jsonl`, `expected.json` (×2) |
| Go | `backend/orchestrator/internal/app/a2ui` | domaine (validateur) | `validator.go` (`CodeMissingRoot`, contrôle en fin de `validateComponents`), `validator_test.go`, `invalid_fixtures_test.go` (déjà piloté par `expected.json`) |
| Go | `backend/orchestrator/acceptance` | acceptation (tag `acceptance`) | un test, modèle `orchestrate_a2ui_version_test.go` `TestB3ter_V09AfterV10SurfaceIsCompensated` (`startLoggedGenesisApp`, `v10KPI()`) : l'agent émet `v10KPI()[0]`, un `updateComponents` sans `root`, puis `v10KPI()[2]` ; suite exacte attendue : `working`, `createSurface` relayé, `deleteSurface` (agent `orchestrateur`, version `1.0`), `failed « A2UI invalide »` sur la même tâche, rien d'autre ; puis `requireHonestFailureCommentary` et `strings.Contains(logs, "missing_root")` (le code n'est visible que dans le journal) |
| Flutter | `packages/entities/catalog` | entité (validateur) | `validated_envelope.dart` (`ValidationCodes.missingRoot`), `genesis_message_validator.dart` (`_validateComponents`), tests `genesis_message_validator_test.dart` (dont le test `component_cap`, à réécrire), `parity_invalid_fixtures_test.dart` |
| Flutter | `testing/backend_fakes` | test | `test/contract_invalid_fixtures_test.dart` : ensemble fermé `known` (3e lecteur de `v2/invalid/expected.json`) à compléter par `missing_root` |
| Flutter | `apps/genesis_canvas/test/pages` | test | `genesis_canvas_page_engine_refusal_test.dart` et `genesis_canvas_page_test.dart` (`_withoutRoot`) : réécrits sur un refus du moteur seul qui reste possible (composant orphelin) |
| Flutter | `apps/genesis_canvas/test/acceptance` | acceptation | `validateur_root.feature` + steps (RT-01, RT-02) |

Pas de nouvelle couche, pas de changement de DI, de Bloc ni d'API publique (un code de plus dans `ValidationCodes`).

## Contrats
- Code fermé `missing_root` ajouté aux deux listes (Go, Dart) ; aucun texte brut du fournisseur renvoyé, détail fixe sans valeur reçue.
- Ordre des contrôles (revue du plan P5) : boucle existante sur les composants, puis seulement si elle réussit, `root` absent → `missing_root`. Le contrôle est **sans état** : il passe avant les codes à état. Dart : avant le refus du décodeur (`decodable`), `unknown_surface` et `component_cap`. Go : avant `Registry.Apply`, donc avant `unknown_surface`, `foreign_surface`, `component_cap` et `message_cap` (un message refusé n'est pas compté). Conséquence assumée, identique dans les deux piles : un `updateComponents` sans `root` reçu avant son `createSurface` est refusé `missing_root` et non `unknown_surface`. Un test unitaire par pile le fixe ; côté Dart, sans compensation (surface inconnue).
- `Operation.RootPresent` est **retiré** (P6) : aucun code de production ne le lit (le registre utilise `ComponentIDs`) et il vaudrait toujours vrai sur un succès. `validateComponents` utilise un booléen local `hasRoot`. Sites de test à adapter : `validator_test.go:222` (retirer `!op.RootPresent ||`), `genesis_fixtures_test.go:167` (`!reflect.DeepEqual(op.ComponentIDs, []string{"root"})`), `registry_test.go:30-37` (retirer le calcul de `root` dans `update()` ; les `Operation` partielles du registre isolé restent). `Registry.Complete` reste utile (`createSurface` sans `updateComponents`, références non résolues) : son commentaire est mis à jour.
- Fixtures (P3) : `createSurface` `kpi`, puis un `updateComponents` à un seul composant valide d'id ≠ `root` (`{"id":"main","component":"KeyIndicator","data":<liaison>}`), pour qu'aucun autre code ne se déclenche. v2 : `"version":"1.0"`, liaison `{"@path":"/kpi"}` ; v1 : `"version":"v0.9"`, `{"path":"/kpi"}` ; `${CATALOG_ID}` dans les deux. Lecteurs : v2 par Go, Dart (`parity_invalid_fixtures_test.dart`) et `testing/backend_fakes` ; v1 par Dart seul (fil hérité).
- Garantie structurelle du compte `message_cap` : `relay` n'appelle `Apply` que si `Validate` réussit, et le premier refus termine la tâche ; un refus `missing_root` n'est donc jamais compté (prouvé de bout en bout par `TestB3quater`).
- Le registre Go et la compensation côté client sont inchangés : un refus du validateur suit déjà le chemin commun (pdr-0056).

## Références
- `product/architecture/agents-protocols.md` (validation côté client, codes fermés), `frontend-screen.md`, `quality.md` : mis à jour à la clôture (le premier l'est par la mise à jour documentaire de Définir).
- Notes `knowledge/` : [genui-migration-to-a2ui-packages] (cas T14), [genui-a2ui-security], [genui-custom-catalog-item].
- `a2ui_core` 0.10.0, `component_model.dart` `checkComponentsUpdate` : le moteur exige `root` après fusion du lot ; le validateur est plus strict (pdr-0102 D1).

## Risques
- Un producteur envoie un delta sans `root` → aucun ne le fait (32 messages vérifiés par script ; revue du plan : agents Go via `kit.SurfaceSkeleton`, `llmcompose`, journaux v0.9 et v1.0, exemples Widgetbook, tests Go : tous portent `root`).
- Trois tests existants encodent l'ancien comportement et passent au rouge (essai de la revue) : `genesis_canvas_page_engine_refusal_test.dart`, `genesis_canvas_page_test.dart` (`_withoutRoot`, « accepté par le validateur, refusé par le moteur, en capture »), `genesis_message_validator_test.dart` (`component_cap`, lots sans `root`). Les deux premiers sont les seuls tests du cas réel de pdr-0096 D5, qui reste en vigueur (pdr-0101 D4) : ils sont **réécrits** sur un refus du moteur seul encore possible (un composant orphelin : le validateur l'accepte, le moteur `strict` le refuse, « not reachable from 'root' »), et non inversés (T14).
- RT-01 : « aucune erreur n'est signalée » ne prouve pas que le moteur ne reçoit pas le message (ses refus partent sur `errorSink`) → T14 (b) l'assert sur `rig.errors`.
- Dérive Go/Dart → fixture partagée lue par les deux piles via `expected.json`.
- Message accepté par le validateur puis refusé par le moteur pour une autre raison → hors périmètre (pdr-0096 D5).

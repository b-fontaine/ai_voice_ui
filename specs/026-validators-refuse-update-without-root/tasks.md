# 026 — Tâches

Format : `- [ ] Txx [P?] <pile> — <tâche> · test d'abord : <test qui doit échouer>`.

## Gherkin
- [ ] T00 Docs — PDR-0102, `a2ui-validator-root-026.feature`, index, `agents-protocols.md` (fait par `product-steward` à Définir)
- [ ] T01 Flutter — automatiser RT-01 et RT-02 dans `apps/genesis_canvas/test/acceptance/` (nouveau `validateur_root.feature`) · test d'abord : RT-01 rouge (le panneau montre « accepté », ou code absent) ; RT-02 vert d'emblée (caractérisation)
- [ ] T02 Go — acceptation (tag `acceptance`) dans `backend/orchestrator/acceptance` : un agent émet `createSurface` puis `updateComponents` sans `root` → refus `missing_root` et compensation · test d'abord : le message est accepté (aucun refus)

## TDD
- [ ] T10 Contrat — fixture `update_without_root.jsonl` (v2 et v1) + `expected.json` (`missing_root`) · test d'abord : parité Go (`invalid_fixtures_test.go`) et Dart (`parity_invalid_fixtures_test.dart`) rouges (code obtenu `null`/aucun refus)
- [ ] T11 [P] Go — `CodeMissingRoot` et contrôle de `root` en fin de `validateComponents` ; test unitaire : sans `root` → `missing_root` ; avec `root` accepté ; un composant interdit sans `root` → `component_not_allowed` (priorité) · test d'abord : ces tests rouges
- [ ] T12 [P] Flutter — `ValidationCodes.missingRoot` et contrôle dans `_validateComponents` ; mêmes cas dans `genesis_message_validator_test.dart` ; compensation sur surface active (retrait, blocage) · test d'abord : rouges
- [ ] T13 Flutter + Go — vérifier qu'aucun exemple du contrat, journal de rejeu ni composeur n'est refusé (tests existants) ; corriger `RootPresent` (retirer s'il est mort) · test d'abord : les suites existantes restent vertes

## Clôture
- [ ] T90 `tools/loop/gate.sh --full` vert
- [ ] T91 Revue architect-reviewer + refactorisations
- [ ] T92 `gate.sh --full` vert après refactorisation ; `product/architecture/{frontend-screen,quality}.md` ; `progress.md` ; fusion et `publish.sh`

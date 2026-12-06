# 026 — Les validateurs A2UI refusent un `updateComponents` sans composant `root`

> **En bref.** Un message `updateComponents` sans composant `root` est refusé par le validateur du client (Dart) et par celui de l'orchestrateur (Go), avec le même code fermé `missing_root`. Le panneau du protocole montre alors « refusé » au lieu d'« accepté » suivi d'un refus silencieux du moteur (cas réel relevé en T14 de 022).

- **Jalon** : après le talk (pdr-0092) ; backlog « après le talk ».
- **Exigences visées** : FR-05 (le panneau du protocole dit vrai), RG-14 (surface complète ou retirée), NFR de sécurité A2UI (défense en profondeur côté client, pdr-0053).
- **Décisions applicables** : [pdr-0101](../../product/decisions/pdr-0101-026-validators-refuse-update-without-root.md) (le porteur décide le principe), pdr-0102 (condition et code, tranchés par l'assistant, pdr-0062), pdr-0096 D4/D5, pdr-0098, pdr-0053, pdr-0056.
- **Hors périmètre** : le contrôle de fin de tâche `incomplete_surface` du registre Go (inchangé) ; tout autre refus du moteur seul (pdr-0096 D5 reste la règle) ; les références d'enfants non résolues et les composants orphelins (le moteur `strict` les refuse déjà, hors de ce périmètre) ; le catalogue et le contrat v2 (aucun changement de schéma).

## Règles
- **Condition (pdr-0102 D1)** : chaque `updateComponents` contient un composant d'id `root`. Les 32 messages `updateComponents` des journaux, exemples et composeurs du dépôt la respectent déjà.
- **Code (D2)** : nouveau code fermé commun `missing_root` (Go `CodeMissingRoot`, Dart `ValidationCodes.missingRoot`). `incomplete_surface` reste le contrôle de fin de tâche.
- **Priorité (D3)** : tous les autres refus de composants passent avant (`bad_component_count`, `bad_component`, `duplicate_component_id`, `component_not_allowed`, `bad_property`, `bad_children`).
- **Affichage (D5)** : chemin commun des refus. Sur une surface active : retrait et blocage (pdr-0056) ; le panneau montre « refusé » et le code ; aucune erreur du moteur, car le message ne l'atteint pas.

## Scénarios (Gherkin)
- RT-01 — Un `updateComponents` sans `root` est refusé, la surface est retirée et le refus se voit au panneau (`product/functional/features/a2ui-validator-root-026.feature`)
- RT-02 — Un `updateComponents` avec `root` reste accepté (non-régression, même fichier)
- Côté Go : tests d'acceptation (build tag `acceptance`) de l'orchestrateur : un agent qui émet un `updateComponents` sans `root` voit son message refusé `missing_root` et ses surfaces compensées.

## Critères d'acceptation
- [ ] RT-01 et RT-02 automatisés (Flutter) et verts ; test Go d'acceptation vert
- [ ] Fixture négative `update_without_root.jsonl` dans `contracts/a2ui/genesis/v2/invalid/` (parité Go et Dart, et `testing/backend_fakes`) et `v1/invalid/` (Dart seul, fil hérité), entrées `expected.json` → `missing_root`
- [ ] Tests unitaires du validateur Go et du validateur Dart : refus sans `root`, accepté avec `root`, priorité des autres codes
- [ ] Aucun journal de rejeu ni exemple du contrat n'est refusé (tests existants verts, sauf trois tests qui encodaient l'ancien comportement et sont réécrits : T12, T14)
- [ ] `tools/loop/gate.sh --full` vert
- [ ] Revue d'architecte : CONFORME (ou refactorisations appliquées)
- [ ] `product/architecture/` (agents-protocols, frontend-screen, quality) à jour à la clôture

## Questions ouvertes
Aucune. Détails tranchés par l'assistant (pdr-0062) : condition « chaque message » et code `missing_root` ; à signaler au porteur dans `progress.md`.

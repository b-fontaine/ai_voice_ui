---
id: pdr-0102-026-missing-root-code-and-condition
title: "PDR-0102 — 026 : code de refus `missing_root` et condition « chaque updateComponents porte root »"
area: decisions
status: validated
updated: 2026-12-06
sources: [specs/022-genui-to-a2ui-packages/status.md, knowledge:genui-migration-to-a2ui-packages, knowledge:genui-a2ui-security]
links: [pdr-0101-026-validators-refuse-update-without-root, pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6, pdr-0098-a2ui-v1-0-wire-genesis-v2, pdr-0053-client-side-a2ui-validation-from-007, pdr-0056-failed-agent-partial-surfaces-removed, pdr-0062-standing-rule-sheet-wins-assistant-decides-ui-details, p-ar-agents-protocols, p-fn-feature-a2ui-validator-root-026, genui-migration-to-a2ui-packages, genui-a2ui-security]
tags: [pdr, decision, a2ui, validateur, missing_root, a2ui_core, "026", assistant-decided]
decision_status: acceptée
decided_on: 2026-12-06
decided_by: "Assistant (délégation du porteur, pdr-0062)"
scope: technique
supersedes: []
superseded_by: null
---
# PDR-0102 — 026 : `missing_root` et condition « chaque `updateComponents` porte `root` »

> **En bref.** Détails laissés à 026 par [pdr-0101](pdr-0101-026-validators-refuse-update-without-root.md), tranchés par l'assistant sous [pdr-0062](pdr-0062-standing-rule-sheet-wins-assistant-decides-ui-details.md) (**contestables**) : **chaque** `updateComponents` doit contenir un composant d'id `root` ; nouveau code fermé commun **`missing_root`** ; contrôle placé après les autres contrôles de composants ; parité par fixtures partagées.

Part de l'assistant : il a tranché ces détails techniques que ni la fiche ni pdr-0101 ne fixent, et les signale dans son compte rendu. Le porteur a décidé le principe (pdr-0101) ; aucune parole du porteur n'est invoquée ici.

## Contexte
- pdr-0101 : les validateurs du client (Dart) et du Go refusent un `updateComponents` sans `root`. Il laisse à 026 le code de refus et la condition exacte.
- Le moteur `a2ui_core` 0.10.0 `strict` n'exige `root` qu'**après fusion** du lot avec les composants déjà présents (`checkComponentsUpdate`) [genui-migration-to-a2ui-packages].
- Règle « chaque `updateComponents` porte un graphe complet » : [pdr-0096](pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md) D6. Les journaux, exemples et composeurs du dépôt la respectent (32 messages vérifiés).
- `incomplete_surface` existe déjà : contrôle de fin de tâche du registre Go (surface sans `root` à la fin de la tâche), non porté par le client.

## Options
1. **Chaque `updateComponents` contient `root`** (retenue) ; ou seulement le premier d'une surface ; ou `root` exigé après fusion comme le moteur.
2. Réutiliser `incomplete_surface` ou `bad_component` comme code ; ou créer `missing_root`.

## Décision
- **D1. Condition.** **Chaque** `updateComponents` doit contenir un composant d'id `root`. Un lot partiel (delta sans `root`) est refusé **même si `root` existe déjà** : voulu, les producteurs Genesis ne font pas de delta. Plus strict que le moteur, cohérent avec « le validateur est plus strict que le moteur ».
- **D2. Code.** Nouveau code fermé commun **`missing_root`** (Go `CodeMissingRoot`, Dart `ValidationCodes.missingRoot`). `incomplete_surface` reste le contrôle de fin de tâche côté serveur.
- **D3. Ordre.** Le contrôle de `root` vient **après** tous les autres contrôles de composants (`bad_component_count`, `bad_component`, `duplicate_component_id`, `component_not_allowed`, `bad_property`, `bad_children`) : ces codes gardent la priorité.
- **D4. Parité.** Fixture négative partagée `update_without_root.jsonl` (composants valides par ailleurs) dans `contracts/a2ui/genesis/v2/invalid/`, entrée `expected.json` → `missing_root` ; doublon dans `v1/invalid/` (rejeu v0.9, même validateur côté client, wire héritée).
- **D5. Affichage.** Refus par le chemin commun ([pdr-0056](pdr-0056-failed-agent-partial-surfaces-removed.md) : surface active retirée et bloquée ; panneau « refusé » + code `missing_root`). Aucune erreur du moteur : le message ne l'atteint pas.

## Raisons
- Un graphe complet à chaque message est la règle de pdr-0096 D6 ; la condition la plus simple à vérifier, identique en Go et en Dart, sans état de fusion.
- Un code distinct de `incomplete_surface` garde deux diagnostics différents : message mal formé (refus immédiat) et tâche terminée sans `root`.
- Garder la priorité aux codes existants évite de changer les verdicts des fixtures actuelles.

## Options écartées
- **Premier `updateComponents` seulement** ou **règle après fusion** : validateur à état de fusion, plus complexe, sans producteur qui en ait besoin.
- **Réutiliser `incomplete_surface`** : confondrait un refus de message et un contrôle de fin de tâche.

## Conséquences
- [p-ar-agents-protocols](../architecture/agents-protocols.md) : `missing_root` ajouté aux codes fermés ; autres pages d'architecture complétées par 026 à sa clôture.
- Scénarios Flutter : [p-fn-feature-a2ui-validator-root-026](../functional/features/a2ui-validator-root-026.feature) (RT-01, RT-02) ; pendant Go (validateur, registre, compensation) en Go (tag `acceptance`) et par les fixtures partagées.

## Réexaminer si
- `a2ui_core` change la règle `root` en `strict` ;
- une version du protocole admet des `updateComponents` partiels (deltas).

## Historique
| Date | Événement | Qui |
|---|---|---|
| 2026-12-06 | Acceptée : détails de pdr-0101 tranchés à l'étape Définir de 026 (règle permanente pdr-0062). Contestable par le porteur | Assistant (délégation du porteur, pdr-0062) |
| 2026-12-06 | Livrée par 026 le 2026-12-06 (`gate --full` vert, 70 contrôles ; `ValidationCodes.missingRoot` côté Dart, `CodeMissingRoot` côté Go ; aucune décision nouvelle) | Assistant (mise en forme) |

Pas d'archive brute.

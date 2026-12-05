---
id: pdr-0100-a2ui-flutter-material-ui-accepted-next-upgrade
title: "PDR-0100 — Une version d'a2ui_flutter qui exige material_ui est acceptée lors d'une prochaine montée"
area: decisions
status: validated
updated: 2026-12-05
sources: [product/roadmap/open-questions.md, specs/020-post-talk-knowledge-refresh/status.md, specs/022-genui-to-a2ui-packages/spec.md, knowledge:genui-overview, knowledge:ma-best-practices-review-2026-12]
links: [pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6, pdr-0098-a2ui-v1-0-wire-genesis-v2, pdr-0093-flutter-3-50-1-pinned, pdr-0095-material-ui-migration-flutter-3-50, pdr-0092-post-talk-update-scope-and-order, pdr-0010-pinned-experimental-versions, p-rm-open-questions, p-ar-stack, genui-overview, ma-best-practices-review-2026-12]
tags: [pdr, decision, a2ui_flutter, material_ui, versions, apres-talk]
decision_status: acceptée
decided_on: 2026-12-05
decided_by: "Benoît FONTAINE (porteur), conversation du 2026-12-05 avec l'assistant"
scope: technique
supersedes: []
superseded_by: null
---
# PDR-0100 — `a2ui_flutter` avec `material_ui` accepté à la prochaine montée

> **En bref.** Tranche [Q-96](../roadmap/open-questions.md) (option 2). La restriction de la spec de 022 (« une version plus récente que 0.6.0 seulement si elle n'exige pas `material_ui` ») est levée pour la suite : lors d'une prochaine montée, une version d'`a2ui_flutter` qui exige `material_ui` est acceptée, figée pendant la fonctionnalité qui la monte. Rien ne change aujourd'hui : `a2ui_flutter` 0.6.0 reste figé ([pdr-0096](pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md) D2).

Part de l'assistant : recommandation (option 2 de Q-96) et mise en forme. Le choix est du porteur.

## Contexte
- [Q-96](../roadmap/open-questions.md) : la spec de 022 n'admettait une version plus récente que 0.6.0 que si elle n'exigeait pas `material_ui`. La raison donnée par [pdr-0092](pdr-0092-post-talk-update-scope-and-order.md) (ne pas migrer Material deux fois) est levée : 021 a migré l'app vers `material_ui` 1.12.0 ([pdr-0095](pdr-0095-material-ui-migration-flutter-3-50.md)).
- La section « Unreleased » d'`a2ui_flutter` annonce le passage à `material_ui` [genui-overview], [ma-best-practices-review-2026-12].
- 022 et 024 ont été livrées sur `a2ui_flutter` 0.6.0, qui n'exige pas `material_ui` ([pdr-0096](pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md), [pdr-0098](pdr-0098-a2ui-v1-0-wire-genesis-v2.md)).

## Options
1. Garder la restriction (0.6.0 tant que la version suivante exige `material_ui`).
2. **Accepter une version qui exige `material_ui` si elle est publiée au moment de Définir, figée pendant la fonctionnalité** (retenue).

## Décision
- Lors d'une prochaine montée d'`a2ui_flutter`, une version qui exige `material_ui` est acceptée.
- Elle est choisie à l'étape Définir de la fonctionnalité qui monte le paquet, puis figée sans `^` jusqu'à sa clôture ([pdr-0010](pdr-0010-pinned-experimental-versions.md)). Cette fonctionnalité crée la PDR qui remplace pdr-0096 D2 (pdr-0092 décision 6).
- Aucune montée n'est décidée ici : 0.6.0 reste figé.

## Raisons
- L'app utilise déjà `material_ui` : mêmes types `ThemeData` que le paquet, plus de pont Material à poser.
- Garder la restriction bloquerait toute montée dès que le paquet passe à `material_ui`.

## Options écartées
- **Garder la restriction** : sa raison a disparu avec 021.

## Conséquences
- [pdr-0096](pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md) : condition « Réexaminer si » sur `material_ui` traitée (ligne d'Historique).
- [p-ar-stack](../architecture/stack.md) : mention de Q-96 mise à jour.

## Réexaminer si
- la version qui exige `material_ui` impose une version de Flutter ou de `material_ui` incompatible avec celles figées ([pdr-0093](pdr-0093-flutter-3-50-1-pinned.md), [pdr-0095](pdr-0095-material-ui-migration-flutter-3-50.md)).

## Historique
| Date | Événement | Qui |
|---|---|---|
| 2026-12-05 | Acceptée. Parole du porteur, conversation avec l'assistant de sa session principale, en réponse à onze points recommandés (dont « Q-96 : option 2 ») : « ok pour toutes tes recommandations, enregistre et relance la boucle » | Benoît FONTAINE (porteur), conversation |
| 2026-12-05 | Consignée en PDR ; Q-96 passe à « tranchée → pdr-0100 » | Assistant (mise en forme) |

Pas d'archive brute.

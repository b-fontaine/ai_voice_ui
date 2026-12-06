---
id: pdr-0095-material-ui-migration-flutter-3-50
title: "PDR-0095 — Migration de package:flutter/material.dart vers material_ui 1.12.0 avec Flutter 3.50.1"
area: decisions
status: validated
updated: 2026-12-05
sources: [specs/021-flutter-3-50-dependency-bump/spec.md, specs/021-flutter-3-50-dependency-bump/plan.md, specs/021-flutter-3-50-dependency-bump/research.md, specs/021-flutter-3-50-dependency-bump/status.md, knowledge:ds-material-ui-decoupling, knowledge:adr-0004-ds-visual-base-m3]
links: [pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6, pdr-0100-a2ui-flutter-material-ui-accepted-next-upgrade, pdr-0093-flutter-3-50-1-pinned, pdr-0092-post-talk-update-scope-and-order, pdr-0094-go-1-27-4-and-tool-versions-pinned, pdr-0010-pinned-experimental-versions, pdr-0018-a2ui-v09-genui-0-10-4, pdr-0031-github-actions-ci-linux, p-ar-stack, p-ar-frontend, p-ar-design-system, p-ar-quality, p-rm-open-questions, ds-material-ui-decoupling, adr-0004-ds-visual-base-m3, adr-0008-ds-widgetbook-4-beta, ds-widgetbook-4-spike]
tags: [pdr, decision, material-ui, design-system, flutter, 021]
decision_status: acceptée
decided_on: 2026-12-04
decided_by: "Assistant (décision contrainte), sur délégation du porteur du 2026-10-29"
constraint_basis: [pdr-0093-flutter-3-50-1-pinned, pdr-0092-post-talk-update-scope-and-order, ds-material-ui-decoupling, adr-0004-ds-visual-base-m3, pdr-0031-github-actions-ci-linux]
scope: technique
supersedes: []
superseded_by: null
---
# PDR-0095 — Migration vers `material_ui` avec Flutter 3.50.1

> **En bref.** Flutter 3.50.1 déprécie formellement `package:flutter/material.dart` au profit du paquet autonome `material_ui`. La porte d'analyse (`--fatal-infos`) rend ces 116 dépréciations bloquantes et la spec de 021 interdit les `// ignore`. Seule réponse : migrer l'app vers **`material_ui` 1.12.0**, ce que 021 a fait le 2026-12-04. Décision contrainte, contestable par le porteur. Le widget d'erreur de `genui` 0.10.4 reste un point ouvert ([Q-95](../roadmap/open-questions.md)).

Part de l'assistant : décision contrainte prise par la boucle (fonctionnalité 021, T10b, revue du plan P2), consignée à la clôture.

## Contexte
- [pdr-0093](pdr-0093-flutter-3-50-1-pinned.md) (choix du porteur, via [pdr-0092](pdr-0092-post-talk-update-scope-and-order.md)) fixe Flutter 3.50.1. Ses changements cassants demandent de migrer vers `material_ui` et `cupertino_ui` ([ds-material-ui-decoupling] ; `specs/021-…/research.md` § 1).
- Mesure sous le SDK 3.50.1 : **116 `deprecated_member_use`** (genesis_canvas 45, feature_canvas 41, shared_design_system 27, genesis_widgetbook 2, real_fonts 1), aucun autre diagnostic. La CI analyse en `--fatal-infos` ([pdr-0031](pdr-0031-github-actions-ci-linux.md)) : la porte est rouge sans migration.
- Spec de 021, § Méthode 3 : « Les avertissements de dépréciation nouveaux de l'analyseur sont corrigés dans la même fonctionnalité (pas de `// ignore`). »
- [adr-0004-ds-visual-base-m3] : le design system de l'app repose sur Material 3 **via `material_ui`**.

## Hypothèses
- ✅ La migration ne change pas le rendu : 137 scénarios d'acceptation verts, captures act1 à act3 conformes aux références de 019 (`specs/021-…/status.md`).
- ✅ Seul contact entre `genui` 0.10.4 (encore en `flutter/material`) et le thème de l'app : `FallbackWidget`, affiché quand le rendu d'un composant échoue (revue du code de 021).

## Options
1. **Migrer vers `material_ui`** (retenue)
2. Garder `flutter/material` avec des `// ignore` ou une exception d'analyse
3. Reporter la migration après 022

## Décision
- `material_ui` **1.12.0**, version exacte ([pdr-0010](pdr-0010-pinned-experimental-versions.md)) : en `dependencies` de `genesis_canvas`, `genesis_widgetbook`, `feature_canvas`, `shared_design_system` ; en `dev_dependencies` de `testing/real_fonts`.
- Imports réécrits par `dart fix --apply --code=migrate_design_widgets` (code donné par le README de `material_ui`) ; plus aucun import de `package:flutter/material.dart` dans le code du dépôt ; jamais les deux imports dans un même paquet ([ds-material-ui-decoupling]).
- Widgetbook : `MaterialApp` de `material_ui` dans l'`appBuilder` (contournement 1 de [ds-widgetbook-4-spike]).
- `MaterialUiCompatibilityBridge` **n'est pas posé** autour des surfaces `genui` : il est lui-même `@Deprecated` et la porte refuse `// ignore`. Conséquence pour le widget d'erreur de `genui` : [Q-95](../roadmap/open-questions.md), au porteur.

## Raisons
- Une seule option garde la porte verte sans `// ignore` et respecte adr-0004.

## Options écartées
- **`// ignore` ou exception d'analyse** : interdit par la spec de 021 (§ Méthode 3) ; reste une option de Q-95 (option 2), limitée au pont, que seul le porteur peut retenir.
- **Reporter après 022** : la porte `--fatal-infos` resterait rouge sous Flutter 3.50.1.

## Conséquences
- [p-ar-stack](../architecture/stack.md) : `material_ui` 1.12.0 ; [p-ar-frontend](../architecture/frontend.md), [p-ar-design-system](../architecture/design-system.md) : DS sur `material_ui`, inchangé en principe.
- [p-rm-open-questions](../roadmap/open-questions.md) : Q-95 reste ouverte ; état livré = option 1 (reco), figé par `packages/features/canvas/test/ui/canvas_board_fallback_test.dart` (aucune exception, « An error occurred » affiché ; test à supprimer avec `genui` en 022).
- 022 : `a2ui_flutter` passe lui-même à `material_ui` ; le point de Q-95 disparaît avec `genui`.

## Réexaminer si
- `genui` est remplacé (022) : vérifier qu'aucun paquet n'importe encore `flutter/material` ;
- `material_ui` publie une version majeure ou retire une API utilisée ;
- le porteur retient l'option 2 ou 3 de Q-95.

## Historique
| Date | Événement | Qui |
|---|---|---|
| 2026-12-04 | Prise par la boucle (021, revue du plan P2, T10b), livrée (`gate --full` vert) | Assistant (décision contrainte, contestable) |
| 2026-12-04 | Consignée en PDR à la clôture de 021 | Assistant (mise en forme) |
| 2026-12-05 | [Q-95](../roadmap/open-questions.md) close : sans objet depuis 022 (`genui` et son `FallbackWidget` retirés, [pdr-0096](pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md)). Parole du porteur, conversation avec l'assistant de sa session principale, en réponse à onze points recommandés (« Q-95 : close, son objet a disparu avec 022 ») : « ok pour toutes tes recommandations, enregistre et relance la boucle ». [Q-96](../roadmap/open-questions.md) tranchée → [pdr-0100](pdr-0100-a2ui-flutter-material-ui-accepted-next-upgrade.md). Décision inchangée | Benoît FONTAINE (porteur), conversation |

Pas d'archive brute.

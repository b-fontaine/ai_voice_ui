# 022 — État

- **Étape** : Revue du plan
- **Tentatives** : 0/3
- **Tâche en cours** : —
- **Fichiers touchés** (tâche en cours) : —
- **Branche** : feat/022-genui-to-a2ui-packages
- **Backlog** : après le talk (pdr-0092)
- **Dépend de** : 021
- **Mis à jour** : 2026-12-04

## Journal
| Date | Étape | Fait | Preuve (journal gate.sh, capture) |
|---|---|---|---|
| 2026-12-04 | — | `spec.md` rédigée hors boucle par l'assistant à la demande du porteur, à partir du relevé `specs/020-post-talk-knowledge-refresh/research.md` | — |
| 2026-12-04 | Définir | `plan.md` et `tasks.md` écrits. Versions relevées sur pub.dev : `a2ui_core` 0.10.0 et `a2ui_flutter` 0.6.0 sont les dernières, donc Q-96 ne bloque pas. Choix d'architecture : le décodage passe du convertisseur au gate (décodage → validateur → moteur), pour que les refus de version et de champ inconnu soient visibles au panneau (spec, points 1 et 2). Couture `genesis_engine.dart`. PR #9 lue en référence (ref locale `pr-9-a2ui`), sans fusion | `plan.md`, `tasks.md` |

## Revue d'architecte
<!-- Verdict et R1…Rn ; cocher celles appliquées. -->

## Questions pour le porteur
<!-- Q-xx créées : ce qui est bloqué, ce qui continue. -->

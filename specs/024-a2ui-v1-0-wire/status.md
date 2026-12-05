# 024 — État

- **Étape** : Revue du plan
- **Tentatives** : 0/3
- **Tâche en cours** : —
- **Fichiers touchés** (tâche en cours) : —
- **Branche** : feat/024-a2ui-v1-0-wire
- **Backlog** : après le talk (pdr-0092)
- **Dépend de** : 022
- **Mis à jour** : 2026-12-05

## Journal
| Date | Étape | Fait | Preuve (journal gate.sh, capture) |
|---|---|---|---|
| 2026-12-05 | Définir | `plan.md` et `tasks.md` écrits. Constats : fil minimal (une seule liaison `data`) ; le compositeur LLM produit un plan interne, donc **aucune clé `@` en mode strict** (risque principal de la règle 4 écarté, aucun essai payant) ; `a2ui_core` 0.10.0 exige un catalogue par version. Choix contraints C1 à C5 (`plan.md`) : id `…/genesis/v2` (pdr-0055) ; **pas de variable `A2UI_PROTOCOL_VERSION`** (amende la règle 1 de la spec) ; client direct `"1.0"` seul, scénario embarqué v0.9 admis ; scénarios embarqués régénérés en v1.0 + `act1-replay-v09` ; E-01 de 022 remplacé par W-02 | commit Définir |
| 2026-12-04 | — | `spec.md` rédigée hors boucle par l'assistant à la demande du porteur, à partir du relevé `specs/020-post-talk-knowledge-refresh/research.md` | — |

## Revue d'architecte
<!-- Verdict et R1…Rn ; cocher celles appliquées. -->

## Questions pour le porteur
<!-- Q-xx créées : ce qui est bloqué, ce qui continue. -->

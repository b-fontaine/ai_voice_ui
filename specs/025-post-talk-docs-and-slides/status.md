# 025 — État

- **Étape** : Rédiger (prochaine tâche : T05)
- **Tentatives** : 0/3
- **Tâche en cours** : —
- **Fichiers touchés** (tâche en cours) : —
- **Branche** : feat/025-post-talk-docs-and-slides
- **Backlog** : après le talk (pdr-0092)
- **Dépend de** : 020 à 024
- **Mis à jour** : 2026-12-05

## Journal
| Date | Étape | Fait | Preuve (journal gate.sh, capture) |
|---|---|---|---|
| 2026-12-04 | — | `spec.md` rédigée hors boucle par l'assistant à la demande du porteur, à partir du relevé `specs/020-post-talk-knowledge-refresh/research.md` | — |
| 2026-12-05 | Définir | Branche `feat/025-post-talk-docs-and-slides` ; `plan.md` et `tasks.md` (T05 à T90). Cycle documentaire avec revue du plan, comme 020. Faits relevés : `68345fc` est le dernier commit du 2026-11-12, `slides/` et `docs/` y sont identiques à `d040b23` (diff vide) : cible du tag ; extension A2A `…/a2ui/v1.0`, `a2a-go` 2.9.0, `openai-go` 4.2.0 dans le backend. La recherche de la spec attrape `gpt-live-1.1` et les ids `genui-*` (stables) : recherche corrigée dans `plan.md`. Règle « historique ou état actuel » (spike SP-03, frise, répétitions restent datés). Publication conditionnée à l'essai réel de 023 (Q-97). | — |
| 2026-12-05 | Revue du plan | `architect-reviewer` (Opus, mode PLAN) : **À AMENDER**, aucun bloquant, P1 à P7 importants, P8 mineur ; tous intégrés dans `plan.md` et `tasks.md` (quatre classes H/P/E/D et inventaire par slide en T05 ; recherche en trois motifs ; sha cité `ee11c95` et algorithme de T81 ; exemple « Profil » converti en v1.0 ; T45 recompte après T40/T41 ; T82 par CDP, T83 sur les chemins du dépôt ; publication gelée depuis `loop` et T91 après l'essai réel de 023). | verdict ci-dessous |

## Revue d'architecte

### Revue du plan (2026-12-05) — VERDICT PLAN : À AMENDER (aucun bloquant)
- [x] **P1 [important]** Règle « historique ou état actuel » trop pauvre : quatre classes (H fait daté, P fonctionnement du projet, E enseignement sur l'écosystème, D avertissement de chapitre), inventaire par slide en T05 ; slides de 02 oubliées (`handleMessage`, `onSubmit`, `addChunk`, `ActionDelegate`, `{"path"}`) ; contenu de 01-intro (`gpt-live-1`, « A2UI v0.9 ») ; frise (`is-now`, `is-future`) ; mesures du 31/10 nommant leur pile.
- [x] **P2 [important]** Recherche de balayage : faux négatifs (noms d'API `genui`, `genesis/v1`, `"…/a2ui/v0.9"`, « pré-1.0 », `v2.7.0`, PDR remplacées) et faux positifs (`-genui`, `knowledge/genui/`) : trois motifs construits depuis les sources.
- [x] **P3 [important]** Traçabilité : sha cité = `ee11c95` (merge-base), formes admises (multiple, substitution `${CATALOG_ID}`, paquet tiers, reformaté, illustration), élisions, algorithme de T81, extraits de `docs/flux` (`<script type="text/plain">`) couverts.
- [x] **P4 [important]** Exemple « Profil » de 02 gardé en illustration convertie en v1.0 (cohérence avec Structure et Data model) ; message réel `genesis/v2` dans « Les choix retenus » ou `docs/` ; numéros de ligne des notes orateur et `data-line-numbers` recalculés.
- [x] **P5 [important]** T45 recompte les chiffres après T40/T41 ; contradiction sur T30 levée (T11 ∥ T30) ; couple « Tâche en cours / Fichiers touchés » par sous-agent ; T41 ne renomme aucun id ; T84 résout chaque `[id]` des slides et de `docs/`.
- [x] **P6 [important]** T82 par script CDP (headless, `vite preview`, Espace pour p05-15, contrôle de débordement, toutes les slides modifiées) ; T83 vérifie aussi les chemins du dépôt cités et `genesis/v1` non présenté comme actuel.
- [x] **P7 [important]** Publication : 025 ne fait pas l'essai (dev-loop § 3) ; fusion sans publication, publication depuis `loop` gelée, T91 après l'essai (repli éventuel), `.badge--open` Q-97 sur `gpt-live-1.1`.
- [x] **P8 [mineur]** Périmètre de T40 élargi (`functional/*`, `backlog`, `backend-production-plan`, `index.yaml` de zone, `decisions/index.yaml` § `inherited` ; jamais `*.feature`) ; badges pdr-0093 à 0098 ; ligne du tag dans `slides/README.md` ; « `68345fc` = version jouée » signalé comme hypothèse au porteur.
- **Conflit avec une décision (au porteur)** : les consignes de l'agent `architect-reviewer` (`.claude/`) exigent « A2UI / GenUI : v0.9 exactement », contraire à pdr-0098 ; déjà prévu dans T50.

## Questions pour le porteur
<!-- Q-xx créées : ce qui est bloqué, ce qui continue. -->

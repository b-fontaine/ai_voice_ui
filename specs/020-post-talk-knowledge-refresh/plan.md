# 020 — Plan technique

Fonctionnalité **documentaire** : cycle réduit comme un spike (dev-loop § 2 bis), soit Définir → Revue du plan → Consigner (tâches T10 à T31) → Vérification → Clôture. Ni Gherkin ni TDD, puisqu'aucun comportement ne change. Une revue d'architecte du plan reste utile ici : elle porte sur le découpage et sur la synthèse des bonnes pratiques.

## Où
| Zone | Fichiers créés ou modifiés | Qui écrit |
|---|---|---|
| `knowledge/<domaine>/**/*.md` | notes corrigées (frontmatter `updated: 2026-12-04` ou plus, `sources` relues ce jour) ; notes nouvelles (voir Contrats) | un sous-agent par tâche T10 à T18, limité à **son** domaine |
| `knowledge/<domaine>/index.yaml` | `summary` et `tags` des notes touchées ; entrées des notes nouvelles ; `description` du domaine | le sous-agent du domaine |
| `knowledge/index.yaml`, `knowledge/tags.yaml` | descriptions de domaine, `entrypoints`, `tasks`, `keywords` (`a2ui_core`, `a2ui_flutter`, `gpt-live-1.1`, `MessageProcessor`…), tags nouveaux | **session principale seulement** (T30), après les tâches de domaine : ces deux fichiers sont partagés |
| `knowledge/decisions/adr-*.md` | ADR `proposée` seulement si la synthèse B recommande de changer une pratique réutilisable | session principale (T20) via `kb-curate` |
| `product/` | renvois cassés par un changement d'id (aucun attendu, voir Contrats) ; `Q-xx` pour une pratique propre au produit remise en cause ; ligne de [p-rm-beyond] sur A2UI v1.0 → 024 (pdr-0092, « à noter par 020 ou 024 ») | session principale (T20, T91) via `product-curate` |
| `specs/020-*/`, `specs/progress.md` | état, journal, liste des notes touchées | session principale |

Aucun fichier sous `apps/`, `packages/`, `testing/`, `backend/`, `spikes/` ; ni `AGENTS.md`, `CLAUDE.md`, `.claude/`, `tools/loop/`.

## Contrats
- **Ids stables.** Une note corrigée garde son `id` et son chemin, même si le titre change (ex. `genui-a2ui-v1-rc` devient la note « A2UI v1.0 » sans changer d'id ; `genui-a2ui-messages` reste la référence du fil v0.9, encore en usage jusqu'à 024). Les ids sont cités dans `product/`, `specs/` et les ADR : un renommage casserait ces renvois. Exception admise seulement si la note change de sujet ; alors l'ancienne note devient un renvoi d'une ligne vers la nouvelle (jamais supprimée).
- **Le domaine `genui` garde son nom et son préfixe** `genui-` : il couvre désormais « UI générative A2UI » (`a2ui_core`, `a2ui_flutter`, `a2ui_agent`, et `genui` en historique). Sa description le dit.
- **Notes nouvelles (minimum)** :
  - `genui-migration-to-a2ui-packages` (`genui/migration/to-a2ui-packages.md`) : `genui` 0.10 → `a2ui_core` 0.10 + `a2ui_flutter` 0.6, correspondances de types, changements de comportement, les quatre pièges relevés par la PR #9 ;
  - `genui-a2ui-v09-to-v10` (`genui/a2ui/v09-to-v10.md`) : changements du fil v0.9 → v1.0 (préfixe `@`, version `"1.0"`, catalogue reconstruit, fonctions, `createSurface`, MIME) ;
  - `genui-a2ui-packages-overview` (`genui/core/a2ui-packages.md`) si `genui-overview` dépasse 60 lignes en absorbant les trois paquets ; sinon `genui-overview` les présente ;
  - note de synthèse des bonnes pratiques (T20), id `ma-best-practices-review-2026-12` (`multi-agent/architecture/best-practices-review-2026-12.md`), `status: opinion`, datée.
- **Relevés datés intouchés** : notes `proj-*`, ADR, notes de spike (`*-spike`, `*-v03-compat`…) et passages « Historique » restent tels quels ; un fait dépassé y reçoit au plus une ligne « ⚠️ dépassé le 2026-12-04, voir [id] ».
- **Statut** : un fait relu sur la page officielle ce jour → `verified` ; non relu (page indisponible, accès refusé) → la note l'écrit (« non vérifié le 2026-12-04 ») et garde son statut d'avant ou passe à `sourced`. Jamais de fait tiré de `research.md` seul.
- **Notes déjà mises à jour par 021** (16 notes à `updated: 2026-12-04` : versions Flutter, Go, bloc, DI, Widgetbook, `material_ui`, a2a-go 2.9, `bdd_widget_test`, `bloc_test`…) : relues seulement pour les liens vers les notes nouvelles.
- **Bonnes pratiques (B)** : la synthèse recommande, ne tranche pas. Pratique réutilisable à changer → ADR `proposée` (`kb-curate`) ; pratique propre à Genesis Canvas → `Q-xx` non bloquante (`product-curate`). Aucune règle d'AGENTS.md n'est modifiée (interdit à la boucle).

## Références
- Spec : `spec.md` (tableau A, points B, critères) ; relevé de départ : `research.md` (§ 1 à 8, piste à revérifier) ; constats de 021 : `specs/021-flutter-3-50-dependency-bump/research.md`.
- Décisions : pdr-0092 (périmètre et ordre), pdr-0010 (épinglage), pdr-0093 à pdr-0095 (versions de 021), adr-0001 à adr-0008.
- Base : `knowledge/_conventions.md` ; notes fondatrices [genui-overview], [genui-architecture], [genui-migration-0-10], [genui-a2ui-v1-rc], [ma-package-versions], [rt-gpt-live-overview], [ma-target-architecture], [proto-protocol-map].
- Procédures : skills `kb-curate` (écrire), `product-curate` (Q-xx, roadmap).

## Risques
- **Volume** (environ 150 notes candidates dans 10 domaines, relevé `grep` du 2026-12-04) → une tâche par domaine ou demi-domaine ; chaque sous-agent trie d'abord ses notes en « à corriger / à relire seulement / inchangée » et consigne ce tri dans son compte rendu ; une note sans fait daté (UX, couleurs, Atomic Design…) n'est pas réécrite.
- **Fait tiré du relevé sans relecture** → règle « Statut » ci-dessus ; T31 vérifie par échantillon que chaque note modifiée cite une URL officielle.
- **Collision d'écriture** entre sous-agents → chacun n'écrit que sous `knowledge/<son domaine>/` ; `tags.yaml` et `knowledge/index.yaml` ne sont touchés qu'en T30 ; au plus deux sous-agents en même temps, sur deux domaines distincts.
- **Renvois cassés** (`product/`, `specs/`, ADR) → ids stables ; `kb_lint` et `product_lint` en T30 et T90.
- **Note qui dépasse 60 lignes** en absorbant les nouveautés → scinder (une idée par note), `kb_lint` le signale.
- **Pages officielles inaccessibles** (jeton, quota) → écrire « non vérifié » plutôt que deviner ; une tâche ne compte pas d'échec pour une page indisponible.

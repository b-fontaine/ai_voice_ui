# 020 — État

- **Étape** : Consigner
- **Tentatives** : 0/3
- **Tâche en cours** : —
- **Fichiers touchés** (tâche en cours) : —
- **Branche** : feat/020-post-talk-knowledge-refresh
- **Backlog** : après le talk (pdr-0092)
- **Dépend de** : 021 (publiée, `c37d734`)
- **Mis à jour** : 2026-12-04

## Journal
| Date | Étape | Fait | Preuve (journal gate.sh, capture) |
|---|---|---|---|
| 2026-12-04 | — | `spec.md` rédigée hors boucle par l'assistant à la demande du porteur, à partir du relevé `specs/020-post-talk-knowledge-refresh/research.md` | — |
| 2026-12-04 | Définir | `plan.md` et `tasks.md` écrits : cycle réduit (Définir → Revue du plan → Consigner → Vérification → Clôture) ; T10 à T18 un sous-agent par domaine (au plus deux en parallèle, chacun n'écrit que sous son domaine) ; T20 synthèse des bonnes pratiques ; T30 index partagés ; T31 audit des critères. Ids stables (renvois de `product/` et `specs/`). Aucune décision nouvelle (pdr-0092). Branche `feat/020-post-talk-knowledge-refresh` créée depuis `loop` (= `origin/main` `c37d734`). Base : `kb_lint` 274 notes, 0 erreur ; 241 notes à `updated` < 2026-11-01 | `plan.md`, `tasks.md` |
| 2026-12-04 | Revue du plan | architect-reviewer (Opus), mode PLAN : **À AMENDER** (P1 bloquante, P2 à P7 importantes, P8 mineure) ; P1 à P8 intégrées à `plan.md` (§ Ordre et protocole, § Recherche de balayage commune, § Contrats) et `tasks.md` (T05, attribution des dossiers, T18a/T18b, T16 avant T13) | verdict ci-dessous |
| 2026-12-04 | Consigner (T05) | Balayage de départ (recherche commune de `plan.md`, `--include='*.md'`, depuis `knowledge/`). Colonnes : notes du dossier / notes avec occurrence / occurrences / notes à `updated` < 2026-11 (hors 2026-11 et 2026-12). T10 12/12/113/12 · T11 7/7/64/7 · T12 6/6/28/6 · T13 11/8/16/11 · T14 19/6/7/19 · T15 28/10/43/24 · T16 27/14/39/25 · T17 47/16/31/46 · T18a 59/28/104/56 · T18b 43/14/24/35 · hors tâche (`projects/`, `decisions/`) 19/10/266/18 · `knowledge/index.yaml` 23 lignes. Total hors « hors tâche » : 121 notes avec occurrence, 469 occurrences. `realtime-voice/` n'a pas d'autre sous-dossier que ceux de T13 et T14 | base de T31 |
| 2026-12-04 | Consigner (T10) | Sous-agent (Sonnet). **8 notes réécrites** pour `a2ui_core` 0.10.0 / `a2ui_flutter` 0.6.0 (`genui-overview`, `genui-architecture` 51 lignes sans scission, `genui-data-model`, `genui-error-reporting`, `genui-multiple-surfaces`, `genui-user-actions`, `genui-catalog-ids`, `genui-custom-catalog-item`) ; **4 à bandeau** (`genui-conversation-events`, `genui-prompt-builder`, `genui-migration-from-0-7`, `genui-migration-0-10`) ; **créée** `genui-migration-to-a2ui-packages` (46 lignes) : les quatre pièges de la PR #9 revérifiés dans le code d'`a2ui_core` 0.10.0 (`protocol_version.dart`, `generic_binder.dart`, `data_model.dart`, `messages.dart`) ; deux lignes du guide officiel dépassées en 0.10.0 signalées (`metadata` v0.9 propriété ordinaire depuis 0.7.0, `addCatalog` depuis 0.9.0). Sources : API pub.dev, guide `dart_genui_to_1_0.md`, CHANGELOG `main` d'`a2ui_flutter`, schéma v0.9, archives `dart pub cache add`. Rien de « non vérifié ». Écart relevé : le CHANGELOG d'`a2ui_flutter` dit ré-exporter `a2ui_core`, le code non (la note suit le code). `genui-prompt-builder` passe à T11 (conflit de portée) | `kb_lint --write-tags` puis `kb_lint` : 275 notes, 0 erreur, 0 avertissement ; `product_lint` 0 erreur |

## Revue d'architecte
### Revue du plan (mode PLAN, Opus, 2026-12-04) — **À AMENDER** (1 bloquante, 6 importantes, 1 mineure regroupée)
- [x] **P1 bloquante** — protocole par sous-agent impossible à garder vert : `kb_lint` échoue sur `tags.yaml désynchronisé` dès qu'un tag change (fichier partagé), liens vers des ids pas encore créés, lint croisé de deux sous-agents → `plan.md` § Ordre et protocole (T10 puis T12 seules, puis T11, T16 avant T13 ; sous-agents sans `tags.yaml` ni `knowledge/index.yaml` ; `--write-tags` et commit par la session principale après chaque tâche ; reprise par `kb_lint`)
- [x] **P2** — recherches par tâche incomplètes (notes sans propriétaire : `mocktail-essentials`, `bloc-no-non-serializable-state`, `arch-dto-mappers`, `arch-recommended-dependency-rules`, trois notes `performance/`, `genui-voice-bridge`, cinq notes `agent-protocols/` ; « `` `genui` 0.10.4 `` » raté) → recherche de balayage commune dans `plan.md`, T05 (comptes de départ), attribution exhaustive des dossiers dans `tasks.md`
- [x] **P3** — quand réécrire ou geler une note `genui-*` → règle réécrire (équivalent `a2ui_*`) / bandeau (sans équivalent, relevés de migration) ; scission possible de `genui-architecture`
- [x] **P4** — notes datées par 021 incomplètes ([ma-package-versions], [ma-backend-sdk-go]) → dans la portée de 020 ; T31 contrôle le contenu, pas la date
- [x] **P5** — besoins de 022 à 024 : `strict` et noms en `@` (T16), HTTPS et `127.0.0.1` dans `MIGRATION_4.0.0.md` (T16), propriétaire unique des faits `openai-go` v4 (T16 avant T13), types `a2ui_*` dans [bloc-no-non-serializable-state] (T18b), verdict sur l'adaptateur `MessageProcessor` (T20), `tasks` de l'index (T30)
- [x] **P6** — synthèse portable (sans pdr ni produit), épinglage déjà tranché (pdr-0092 décision 6), « Réexaminer si » d'adr-0001 à 0008 et pdr-0018, table de verdicts au-delà de 60 lignes, propositions touchant AGENTS.md § 2 listées dans `progress.md`
- [x] **P7** — sources de repli officielles (`dart pub cache add`, `go mod download` depuis le scratchpad) ; PR #9 piste seulement, pièges revérifiés dans le code d'`a2ui_core` 0.10.0 / `a2ui_flutter` 0.6.0 ; mention exacte « non vérifié le 2026-12-04 »
- [x] **P8 mineure** — T18 scindée (T18a `design-system/` + `ux/`, T18b `knowledge/testing/` + `flutter-di-state/`) ; 15 entrypoints = maximum ; audit T31 par commandes, ids cités dans `specs/022-*` à `025-*` ; ligne [p-rm-beyond] justifiée par pdr-0092 § Conséquences

## Questions pour le porteur
<!-- Q-xx créées : ce qui est bloqué, ce qui continue. -->

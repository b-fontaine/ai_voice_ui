# 025 — Tâches

Fonctionnalité documentaire : ni Gherkin ni TDD (aucun comportement ne change). Le « test d'abord » de chaque tâche est un **constat avant correction** : la recherche de balayage (`plan.md` § Recherche de balayage) sur les fichiers de la tâche trouve l'état périmé ; après la tâche, chaque reste est classé historique ou justifié dans `status.md`.

Ordre (`plan.md` § Ordre et protocole) : T05 → (T10 ∥ T20) → (T11 ∥ T30) → T12 → T40 → T41 → T50 → T80 à T84 → Clôture. `∥` = deux sous-agents en parallèle sur des fichiers disjoints. Commit par la session principale après chaque tâche ou paire.

## Préparer (session principale)
- [ ] T05 Tag local `talk-2026-11-12` sur `68345fc` (annoté) ; balayage de départ compté par fichier dans `status.md` · constat d'abord : `git tag -l talk-2026-11-12` vide ; `git diff d040b23 68345fc -- slides docs` vide

## Rédiger — slides
- [ ] T10 [P] Slides — `02-genui.html` : diagramme du moteur (`MessageProcessor`, `SurfaceModel`, `A2uiSurface`, `CatalogImplementation`), messages en v1.0 tirés de `contracts/a2ui/genesis/v2/`, définition d'un composant tirée du catalogue de l'app (`ComponentImplementation`), frise complétée (décembre 2026), tableau comparatif et slide de décision (pdr-0096, pdr-0098), notes orateur ; extraits tracés · constat d'abord : la recherche trouve `SurfaceController`, `CatalogItem`, `"v0.9"`, `genui 0.10.4` décrits comme actuels
- [ ] T11 [P] Slides — `03-realtime-voice.html` (`gpt-live-1.1`, `openai-go` v4 si cité, avertissement daté) et `04-a2a-multi-agent.html` (carte d'agent : extension A2UI v1.0, `a2a-go` 2.9.0 ; client : `a2ui_*` ; slides du spike SP-03 laissées historiques et datées) · constat d'abord : `gpt-live-1` dans le tableau des modèles, `…/a2ui/v0.9` dans la carte
- [ ] T12 Slides — `05-project.html` (chiffres et versions du projet, slide finale `p05-15` réécrite « Depuis le talk »), `01-intro.html`, `notes.html`, `README.md`, `STYLEGUIDE.md` (numéros, débranchements, renvois) · constat d'abord : « Dernière minute », « ce soir », « PR #9 en cours » dans `p05-15` et `slides/README.md`

## Rédiger — guide et dépôt
- [ ] T20 [P] Docs — `docs/index.html` et `docs/flux/index.html` (trois flux : GenUI, voix, acte 1) : paquets, types, messages v1.0, modèle · constat d'abord : la recherche trouve `"v0.9"`, `genesis/v1`, `SurfaceController` dans `docs/flux/index.html`
- [ ] T30 [P] Dépôt — `README.md`, `apps/*/README.md`, `backend/**/README.md` et `doc.go`, `contracts/a2ui/genesis/{v1,v2}/README.md` (v1 = catalogue v0.9 conservé pour le rejeu, dit comme tel), `specs/README.md`, `specs/_templates/`, `Taskfile.yml` (descriptions), `.env.template`, commentaires de `docker-compose.yaml` ; `gate.sh --unit go` si un fichier Go ou le compose change · constat d'abord : la recherche sur ces fichiers

## Rédiger — documentation produit et base
- [ ] T40 Product — agent `product-steward`, seul : balayage de `product/` (`README.md`, `architecture/*`, `roadmap/beyond.md`, `roadmap/roadmap.md` avec la section « Après le talk », `index.yaml` : descriptions seulement) selon `plan.md` § Contrats ; `product_lint` à 0 erreur · constat d'abord : la recherche sur `product/` hors `decisions/pdr-*`, `_archive/`, `sources/`
- [ ] T41 Knowledge — `kb-curate` : renvois oubliés par 020 à 024 seulement ; `kb_lint` à 0 erreur · constat d'abord : la recherche sur `knowledge/` hors relevés datés et bandeaux

## Rédiger — porteur
- [ ] T50 `specs/progress.md` : section finale « Reste au porteur (025) » — lignes exactes d'`AGENTS.md` devenues fausses, passages datés de `tools/loop/README.md` et `.claude/skills/dev-loop/SKILL.md` (dont « A2UI v0.9 » de l'agent `architect-reviewer`), tag à pousser, PR #9 à fermer, Q-97 avant publication · constat d'abord : la section n'existe pas

## Vérification
- [ ] T80 Recherche de balayage finale sur toutes les zones ; chaque reste classé dans `status.md`
- [ ] T81 Chaque commentaire `<!-- source: … -->` comparé au fichier au sha cité (script dans le scratchpad)
- [ ] T82 `npm --prefix slides run build` ; capture headless du deck construit : slide finale (`#/p05-15`), slide des messages v1.0, slide d'un composant du catalogue ; images lues et comparées à la spec
- [ ] T83 Aucun lien interne cassé dans `docs/` (script dans le scratchpad)
- [ ] T84 `product_lint` et `kb_lint` à 0 erreur ; `tools/loop/gate.sh --full` vert

## Clôture
- [ ] T90 `status.md` et `progress.md` ; fusion dans `loop` ; `publish.sh` **seulement si l'essai réel de 023 (Q-97) est fait**, sinon `Terminée — publication en attente de Q-97`

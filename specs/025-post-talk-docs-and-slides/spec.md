# 025 — Documentation et slides alignées sur le dépôt mis à jour

> **En bref.** Un lecteur qui arrive sur le dépôt après le talk trouve une documentation, un guide en ligne et des slides qui décrivent le code tel qu'il est : paquets `a2ui_*`, A2UI v1.0, `gpt-live-1.1`, Flutter 3.50. La version des slides jouée le 2026-11-12 reste accessible par un tag git.

- **Jalon** : après le talk ([pdr-0092](../../product/decisions/pdr-0092-post-talk-update-scope-and-order.md), décision 3). **Dépend de 020 à 024** : elle décrit leur résultat. Si l'une d'elles est `Bloquée`, 025 décrit l'état réel et le dit.
- **Exigences visées** : aucune exigence fonctionnelle
- **Décisions applicables** : pdr-0092 ; pdr-0017 (la fiche fait foi) ; conventions `product/_conventions.md` et `slides/STYLEGUIDE.md`
- **Type** : fonctionnalité **documentaire**, cycle réduit comme un spike (dev-loop § 2 bis) : Définir → Rédiger → Vérification → Clôture. Ni Gherkin ni TDD.
- **Autorisation explicite** : la règle de la boucle interdit « logistique et supports du talk ». Le porteur a demandé le 2026-12-04 : « Mettre à jour les slides » et « Mettre à jour les autres éléments de documentation », et a choisi « Deck vivant mis à jour ». Cette fonctionnalité est donc permise, **dans ce périmètre seulement** : contenu technique des slides existantes, aucune logistique, aucun nouveau support.
- **Hors périmètre** : `AGENTS.md`, `CLAUDE.md`, `.claude/`, `tools/loop/` (interdits à la boucle : écarts listés pour le porteur) ; l'historique (PDR, ADR, `specs/` terminées, journaux, relevés datés) n'est jamais réécrit ; pas de nouvelle slide de fond, pas de changement de plan du talk

## Travail attendu

### A. Slides (`slides/`)
1. **Avant toute modification** : vérifier que le tag `talk-2026-11-12` existe sur le commit joué (`68345fc` ou le dernier commit de `slides/` antérieur au 2026-11-12 au soir, à établir par `git log -- slides`). Un tag se crée par `git tag`, mais **se pousse** par le porteur : le signaler dans `progress.md`.
2. `src/sections/02-genui.html` : noms d'API et extraits de code (`SurfaceController` → `MessageProcessor`, `Surface` → `A2uiSurface`, `CatalogItem` → `ComponentImplementation`, noms de paquets), messages A2UI en v1.0 (`"version": "1.0"`, `@path`).
3. `src/sections/03-realtime-voice.html` : `gpt-live-1.1`, `openai-go` v4 si le SDK est cité.
4. `src/sections/04-a2a-multi-agent.html` : versions d'`a2a-go` et de la spécification si citées.
5. `src/sections/05-project.html` : chiffres et versions du projet ; la slide finale en deux temps (« Dernière minute : `genui` est remplacé… », PR #9 « proposée ») devient un état des lieux **« Depuis le talk »** : ce qui a été migré, par quelles fonctionnalités, ce qui reste. Les mentions « ce soir », « PR #9 en cours » disparaissent.
6. `01-intro.html`, `notes.html`, `README.md`, `STYLEGUIDE.md` : références croisées et numéros de slides cohérents ; les notes orateur restent des repères.
7. Chaque extrait de code des slides est **copié du dépôt** (fichier et lignes notés en commentaire HTML), pas réécrit de mémoire.

### B. Guide en ligne (`docs/`)
`docs/index.html` et les trois schémas animés de `docs/flux/` (flux GenUI, flux vocal, acte 1 de bout en bout) : noms de paquets, de types, de messages et de modèle.

### C. Documentation du dépôt
- `README.md` racine, `apps/*/README.md`, `backend/**/README.md` ou `doc.go`, `contracts/a2ui/genesis/*/README.md`, `specs/README.md`, `specs/_templates/`, `Taskfile.yml` (descriptions), `.env.template`, commentaires de `docker-compose.yaml`.
- `product/` : balayage final par `product-curate` (ou l'agent `product-steward`) — `README.md`, `architecture/` (overview, stack, frontend, frontend-screen, backend, agents-protocols, app-channel-contract, replay, security, quality, llm-composer), `roadmap/` (beyond, roadmap : une section « Après le talk » qui renvoie à pdr-0092 et aux fonctionnalités 020 à 025), `index.yaml` (tâches types qui citent `genui`). Les documents `validated` tirés de la fiche ne changent que sur leurs renvois techniques.
- `knowledge/` : seulement les renvois oubliés par 020 à 024.

### D. Ce qui reste au porteur
Section finale de `progress.md` : lignes exactes de `AGENTS.md` devenues fausses (« le package `genui` », « `gpt-live-1` », règles § 2 citant des versions), passages de `tools/loop/README.md` et de `.claude/skills/dev-loop/SKILL.md` datés du talk, tag à pousser, PR #9 à fermer.

## Vérification
- `grep -rn -E "package:genui|\bgenui 0\.10|SurfaceController|gpt-live-1\b|v0\.9|3\.47\.9" README.md docs slides/src apps/*/README.md backend product --include='*.md' --include='*.html' --include='*.yaml'` : chaque occurrence restante est soit historique (PDR, relevé daté, rejeu v0.9), soit justifiée dans `status.md`.
- `npm --prefix slides run build` réussit ; ouverture du deck construit et capture de la slide finale et d'une slide de code (lecture de l'image, comme pour `app-smoke.sh`) ; aucun lien interne cassé dans `docs/`.
- `python3 -I product/_tools/product_lint.py` et `python3 -I knowledge/_tools/kb_lint.py` : 0 erreur ; `tools/loop/gate.sh --full` vert.

## Critères d'acceptation
- [ ] Tag `talk-2026-11-12` créé localement sur le commit joué, à pousser par le porteur
- [ ] Slides, guide en ligne et README décrivent l'état du dépôt après 020 à 024 ; extraits de code tracés
- [ ] Slide finale réécrite en « Depuis le talk », sans formule de circonstance
- [ ] `product/` balayé, lints à 0 erreur ; `beyond.md` et `roadmap.md` à jour
- [ ] Liste « reste au porteur » écrite dans `progress.md`
- [ ] `gate.sh --full` vert

## Questions ouvertes
Aucune. Ton et style des slides : `slides/STYLEGUIDE.md` ; pas de slogans ni d'antithèses, formulations sobres.

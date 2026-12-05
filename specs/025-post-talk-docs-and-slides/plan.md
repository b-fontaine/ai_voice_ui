# 025 — Plan technique

Fonctionnalité **documentaire** : cycle réduit (dev-loop § 2 bis), soit Définir → Revue du plan → Rédiger (T10 à T50) → Vérification (T80 à T84) → Clôture. Ni Gherkin ni TDD : aucun comportement ne change. Une revue du plan (mode PLAN) est faite comme pour 020, parce que la frontière « historique / à mettre à jour » se décide ici.

**Publication** : 025 ne se publie qu'après l'essai réel de 023 ([Q-97](../../product/roadmap/open-questions.md), spec de 023 et ligne 025 de `specs/progress.md`). Sans réponse du porteur à la Clôture : 025 est fusionnée sur `loop`, mais pas publiée (`Terminée — publication en attente de Q-97`).

## Où
| Zone | Fichiers créés ou modifiés | Qui écrit |
|---|---|---|
| `slides/src/sections/02-genui.html` | API, extraits, messages v1.0 | sous-agent T10 |
| `slides/src/sections/03-realtime-voice.html`, `04-a2a-multi-agent.html` | modèle, SDK, versions | sous-agent T11 |
| `slides/src/sections/05-project.html`, `01-intro.html`, `slides/notes.html`, `slides/README.md`, `slides/STYLEGUIDE.md` | slide finale « Depuis le talk », chiffres, renvois croisés | sous-agent T12, **après** T10 et T11 (numéros et renvois) |
| `docs/index.html`, `docs/flux/index.html` | noms de paquets, de types, de messages, de modèle | sous-agent T20 |
| `README.md`, `apps/*/README.md`, `backend/**/README.md`, `backend/**/doc.go`, `contracts/a2ui/genesis/*/README.md`, `specs/README.md`, `specs/_templates/`, `Taskfile.yml` (descriptions), `.env.template`, commentaires de `docker-compose.yaml` | renvois techniques | sous-agent T30 ; `specs/` et `docker-compose.yaml` sont des fichiers partagés : T30 tourne **seule** |
| `product/**` | balayage final, section « Après le talk » de `roadmap.md`, `beyond.md`, `index.yaml` | agent `product-steward` (T40), **seul** (aucun autre sous-agent en même temps) |
| `knowledge/**` | renvois oubliés par 020 à 024 seulement | session principale via `kb-curate` (T41) |
| `specs/025-*/`, `specs/progress.md` | état, journal, liste « reste au porteur » | session principale |

Aucun fichier sous `apps/*/lib`, `packages/`, `testing/`, `backend/**/*.go` hors `doc.go`, `spikes/` ; ni `AGENTS.md`, `CLAUDE.md`, `.claude/`, `tools/loop/` (spec, Hors périmètre).

## Ordre et protocole
1. **T05** (session principale) : tag local `talk-2026-11-12` et balayage de départ compté par fichier dans `status.md` (base de T80).
2. **T10 ∥ T20** (fichiers disjoints), puis **T11 ∥ T30**, puis **T12**, puis **T40** seule, puis **T41**. Deux sous-agents au plus en même temps, jamais sur le même fichier.
3. Après chaque tâche ou paire, la session principale relit le diff (`git diff --stat`), lance le contrôle de la tâche (ci-dessous), puis committe `docs(025): Txx …` avec `git add -- <chemins de la tâche> specs/025-post-talk-docs-and-slides`.
4. **Reprise** : `Tâche en cours` et `Fichiers touchés` tenus dans `status.md`. Le contrôle de reprise d'une tâche est celui de sa zone : `npm --prefix slides run build` (slides), contrôle de liens de T83 (docs), `product_lint` (product), `kb_lint` (knowledge), `gate.sh --unit go` si un `doc.go` ou `docker-compose.yaml` est touché. Vert → commit ; rouge → `git restore` des fichiers listés, tâche reprise.

## Recherche de balayage (corrige celle de la spec)
La recherche de la spec attrape à tort `gpt-live-1.1` (`gpt-live-1\b` : le point est une frontière de mot) et les ids de notes `genui-*`, qui sont **stables** (020, Contrats) et restent légitimes. Recherche retenue, lancée avant (constat) et après (reste justifié) chaque tâche sur ses fichiers :

```sh
grep -rnE 'package:genui|genui[ _]0\.10|genui_a2a|\bgenui\b[^-]|SurfaceController|CatalogItem\b|BasicCatalogItems|gpt-live-1([^.0-9]|$)|openai-go/v3|openai-go v3|"v0\.9"|A2UI v0\.9|v1\.0 RC|3\.47\.9|Dart 3\.13|a2a-go v2\.[0-8]\b' <fichiers>
```

Chaque occurrence restante est classée dans `status.md` : **historique** (relevé daté, PDR, spike, frise chronologique, rejeu v0.9 conservé par pdr-0098) ou **justifiée** (une phrase).

## Contrats
- **Historique ou état actuel.** Une slide ou un paragraphe qui **raconte** un fait daté garde son contenu et dit sa date : spike SP-03 (`genui_a2a`, A2A v0.3, octobre 2026), frise de GenUI (on y **ajoute** les jalons de décembre : `genui` arrêté, `a2ui_core` 0.10.0 / `a2ui_flutter` 0.6.0, A2UI v1.0), répétitions et mesures du talk, PDR remplacées. Une slide qui **décrit le fonctionnement actuel** du projet (architecture du moteur, messages sur le fil, définition d'un composant, carte d'agent, stack, chiffres) passe à l'état du dépôt après 024.
- **Correspondances d'API** ([genui-migration-to-a2ui-packages]) : `SurfaceController` → `MessageProcessor<ComponentImplementation>` ; `Surface` → `A2uiSurface` ; `CatalogItem` → `ComponentImplementation` ; `Catalog` → `CatalogImplementation` ; `surfaceUpdates` / `onSubmit` → `model.onSurfaceCreated` / `model.onAction`. Messages ([genui-a2ui-v09-to-v10], pdr-0098) : `"version":"1.0"`, liaisons `{"@path": …}`, `updateDataModel.path` sans `@`, catalogue `…/genesis/v2`, extension A2A `https://a2ui.org/a2a-extension/a2ui/v1.0`.
- **Extraits de code tracés** (spec A.7) : chaque `<pre>` des slides et de `docs/` qui montre du code du projet est copié d'un fichier du dépôt ; la ligne qui précède porte `<!-- source: <chemin>:<début>-<fin> @ <sha court> -->`. Un extrait d'illustration générique (hors projet) est marqué `<!-- illustration : d'après [id de note] -->` et suit la note. Extraits raccourcis : seules des lignes entières sont omises, signalées par `// …`.
- **Pas de nouvelle slide de fond, pas de changement de plan** : le nombre de slides principales (38) et les débranchements de `slides/README.md` restent ; un débranchement peut perdre ou gagner une ligne de texte, pas une slide. La slide finale (`p05-15`) garde sa place et ses contacts ; son premier temps devient « Depuis le talk » : ce qui a été migré (020 à 024 : Flutter 3.50, `a2ui_core` + `a2ui_flutter`, A2UI v1.0, `gpt-live-1.1` + `openai-go` v4, base de connaissances revérifiée), ce qui reste (essai réel de `gpt-live-1.1`, Q-97 ; réglages de chevauchement, Q-99). Sans « ce soir », « dernière minute », « PR #9 en cours ». Ton : `slides/STYLEGUIDE.md`, sans slogan ni antithèse.
- **Sources des slides** (`STYLEGUIDE.md` § Sources) : `.refs` citent les ids de notes et de PDR à jour (pdr-0096, pdr-0097, pdr-0098 en plus de pdr-0018 quand on parle de l'historique) ; une question ouverte porte `.badge--open`.
- **`product/`** : documents `validated` tirés de la fiche → seuls leurs renvois techniques changent (pdr-0017). PDR, `_archive/`, `sources/`, relevés datés, lignes `Q-xx` closes : jamais réécrits. `roadmap.md` reçoit une section « Après le talk » qui renvoie à pdr-0092 et aux fonctionnalités 020 à 025 ; `beyond.md` est relu (pistes faites par 021 à 024 marquées faites, avec la fonctionnalité). `index.yaml` : les ids `genui-*` restent (stables) ; seules les **descriptions** de tâche qui nomment le moteur changent.
- **Tag** : `git tag -a talk-2026-11-12 68345fc -m "Slides jouées au Meetup Flutter Nantes du 2026-11-12"`. `68345fc` est le dernier commit du 2026-11-12 ; `git diff d040b23 68345fc -- slides docs` est vide, donc `slides/` et `docs/` y sont ceux du dernier commit de slides (`d040b23`). La boucle ne pousse pas le tag (`publish.sh` seul publie) : le porteur le pousse (`git push origin talk-2026-11-12`), signalé dans `progress.md`.

## Références
- Spec : `specs/025-post-talk-docs-and-slides/spec.md` ; décision : pdr-0092 (décision 3), pdr-0017
- Résultats décrits : pdr-0093 à pdr-0095 (021), pdr-0096 (022), pdr-0097 (023), pdr-0098 (024) ; `specs/020-post-talk-knowledge-refresh/research.md`
- Notes `knowledge/` : [genui-migration-to-a2ui-packages], [genui-a2ui-v09-to-v10], [ma-openai-go-v4-migration], [arch-flutter-3-50-upgrade], [ma-best-practices-review-2026-12]
- `slides/README.md`, `slides/STYLEGUIDE.md`, `product/_conventions.md`

## Risques
- Réécrire de l'historique en croyant corriger → règle « Historique ou état actuel » ; la revue du plan et T80 classent chaque reste.
- Extrait de code réécrit de mémoire, faux → commentaire `source:` obligatoire ; T81 vérifie chaque commentaire contre le fichier au sha cité.
- Deck cassé (HTML, fragments, numérotation des débranchements) → `npm --prefix slides run build` après chaque tâche de slides ; T82 capture la slide finale, la slide des messages v1.0 et celle d'un composant du catalogue.
- Lien interne cassé dans `docs/` → T83 (script de contrôle des `href`/`src` relatifs, dans le scratchpad).
- Doc touchée côté Go (`doc.go`, compose) qui casse la porte (tests du compose, `check-compose.sh`) → `gate.sh --unit go` après T30 ; `gate.sh --full` en Vérification.
- Publication avant l'essai réel de 023 → Clôture conditionnée à Q-97 (ci-dessus).

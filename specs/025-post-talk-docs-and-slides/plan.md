# 025 — Plan technique

Fonctionnalité **documentaire** : cycle réduit (dev-loop § 2 bis), soit Définir → Revue du plan → Rédiger (T10 à T50) → Vérification (T80 à T84) → Clôture. Ni Gherkin ni TDD : aucun comportement ne change. Une revue du plan (mode PLAN) est faite comme pour 020, parce que la frontière « historique / à mettre à jour » se décide ici. Verdict : À AMENDER, sans bloquant ; P1 à P8 intégrés ci-dessous (texte complet dans `status.md`).

**Publication (P7)** : 025 ne se publie qu'après l'essai réel de 023 (pdr-0097, Conséquences : « obligatoire avant la publication de 025 » ; [Q-97](../../product/roadmap/open-questions.md)). 025 ne peut pas faire cet essai (dev-loop § 3 : un test réel payant n'a lieu qu'en Vérification d'une fonctionnalité voix) : il relève de 023 rouverte après Q-97, ou du porteur.
- T90 fusionne 025 dans `loop`, mais **ne publie pas** ; `progress.md` porte « publication depuis `loop` gelée : le prochain `publish.sh` emporte 025 ; faire T91 d'abord ».
- **T91** (conditionnelle, après l'essai) : balayage de la zone voix, mise à jour de « non validé en réel » et de « ce qui reste » (p05-15, 03, flux vocal, `product/`), repli sur `gpt-live-1` si l'essai est négatif (pdr-0097), puis `publish.sh`.
- D'ici là, toute mention de `gpt-live-1.1` présentée comme actuelle dans les slides porte `.badge--open` Q-97 (`STYLEGUIDE.md` § Sources).

## Où
| Zone | Fichiers créés ou modifiés | Qui écrit |
|---|---|---|
| `slides/src/sections/02-genui.html` | API, extraits, messages v1.0 | sous-agent T10 |
| `slides/src/sections/03-realtime-voice.html`, `04-a2a-multi-agent.html` | modèle, SDK, versions | sous-agent T11 |
| `slides/src/sections/05-project.html`, `01-intro.html`, `slides/notes.html`, `slides/README.md`, `slides/STYLEGUIDE.md` | slide finale « Depuis le talk », chiffres, renvois croisés | sous-agent T12, **après** T10 et T11 (numéros et renvois) ; contenu de 01-intro compris (`gpt-live-1`, « A2UI v0.9 ») ; chiffres recomptés par T45, pas par T12 |
| `docs/index.html`, `docs/flux/index.html` | noms de paquets, de types, de messages, de modèle | sous-agent T20 |
| `README.md`, `apps/*/README.md`, `backend/**/README.md`, `backend/**/doc.go`, `contracts/a2ui/genesis/*/README.md`, `specs/README.md`, `specs/_templates/`, `Taskfile.yml` (descriptions), `.env.template`, commentaires de `docker-compose.yaml` | renvois techniques | sous-agent T30, en parallèle de T11 (fichiers disjoints ; `specs/README.md` et `specs/_templates/` ne touchent pas `specs/025-*`) |
| `product/**` | balayage final, section « Après le talk » de `roadmap.md`, `beyond.md`, `index.yaml` ; aussi `functional/{glossary,catalog,nfr,requirements,mockups}.md`, `roadmap/backlog.md`, `roadmap/backend-production-plan.md`, les `index.yaml` de zone et `decisions/index.yaml` § `inherited` (ex. adr-0004 « enveloppés par les CatalogItem ») ; jamais un `*.feature` (P8 a) | agent `product-steward` (T40), **seul** (aucun autre sous-agent en même temps) |
| `knowledge/**` | renvois oubliés par 020 à 024 seulement ; **aucun id renommé, fusionné ni supprimé** (P5 d) | session principale via `kb-curate` (T41) |
| `specs/025-*/`, `specs/progress.md` | état, journal, liste « reste au porteur » | session principale |

Aucun fichier sous `apps/*/lib`, `packages/`, `testing/`, `backend/**/*.go` hors `doc.go`, `spikes/` ; ni `AGENTS.md`, `CLAUDE.md`, `.claude/`, `tools/loop/` (spec, Hors périmètre).

## Ordre et protocole
1. **T05** (session principale) : tag local `talk-2026-11-12`, balayage de départ compté par fichier, et **inventaire par slide** (P1) dans `status.md` (base de T10 à T12 et de T80).
2. **T10 ∥ T20** (fichiers disjoints), puis **T11 ∥ T30**, puis **T12**, puis **T40** seule, puis **T41**, puis **T45** (recompte des chiffres, après que `product/` et `knowledge/` ont bougé, P5 a). Deux sous-agents au plus en même temps, jamais sur le même fichier.
3. **Parallèle (P5 c)** : `status.md` tient un couple « Tâche en cours / Fichiers touchés » **par sous-agent**.
4. Après chaque tâche ou paire, la session principale relit le diff (`git diff --stat`), lance le contrôle de la tâche (ci-dessous), puis committe `docs(025): Txx …` avec `git add -- <chemins de la tâche> specs/025-post-talk-docs-and-slides`.
5. **Reprise** : `Tâche en cours` et `Fichiers touchés` tenus dans `status.md`. Le contrôle de reprise d'une tâche est celui de sa zone : `npm --prefix slides run build` (slides), contrôle de liens de T83 (docs), `product_lint` (product), `kb_lint` (knowledge), `gate.sh --unit go` si un `doc.go` ou `docker-compose.yaml` est touché. Vert → commit ; rouge → `git restore` des fichiers listés, tâche reprise.

## Recherche de balayage (corrige celle de la spec ; P2)
La recherche de la spec attrape à tort `gpt-live-1.1` (`gpt-live-1\b` : le point est une frontière de mot) et les ids de notes `genui-*`, qui sont **stables** (020, Contrats) et restent légitimes ; elle manque les noms d'API de `genui` et les versions des PDR remplacées. Recherche retenue, construite à partir des sources, lancée avant (constat) et après (reste) chaque tâche sur ses fichiers, en trois motifs :

```sh
# (a) colonne de gauche de la table de [genui-migration-to-a2ui-packages]
A='package:genui|genui_a2a|SurfaceController|handleMessage|A2uiMessage\b|contextFor|surfaceUpdates|onSubmit|CatalogItem|copyWith\(newItems|BasicCatalogItems|BoundString|A2uiSchemas|ActionDelegate|A2uiTransportAdapter|addChunk|PromptBuilder'
# (b) versions des PDR remplacées (pdr-0018, 0047, 0090, pdr-0096 D1/D6) et des montées 021 à 024
B='v0[._]9|genesis/v1\b|v1\.0 RC|release candidate|pré-1\.0|3\.47\.[0-9]|Dart 3\.13|1\.27\.3|v3\.90\.0|openai-go/v3|v2\.7\.0|flutter_webrtc 1\.6|beta\.14|genui[ _]0\.10|gpt-live-1([^.0-9]|$)|pdr-00(18|47|90)\b'
# (c) le mot genui seul, hors ids (genui-*, *-genui) et chemins (knowledge/genui/)
C='(^|[^-_/[:alnum:]])genui([^-_/[:alnum:]]|$)'
grep -rnE "$A|$B|$C" <fichiers>
```

Chaque occurrence restante est classée dans `status.md` : **historique** (relevé daté, PDR, spike, frise chronologique, rejeu v0.9 conservé par pdr-0098, catalogue `genesis/v1` servi au rejeu) ou **justifiée** (une phrase). Sur `product/`, `knowledge/`, `specs/`, le nombre de restes à classer est élevé : c'est voulu.

## Contrats
- **Quatre classes par slide ou paragraphe (P1)**, tranchées dans l'inventaire de T05 :
  - **(H) fait daté** : contenu gardé, date visible. Une mesure faite avant 021 nomme la pile mesurée (« 31/10, `gpt-live-1`, `genui` 0.10.4 »). Exemples : spike SP-03 (04.6 bis : `genui_a2a`, A2A v0.3, octobre 2026), répétitions et mesures du talk (02 « 31/10… 0,65 s »), PDR remplacées.
  - **(P) fonctionnement du projet** : décrit l'état après 024 (carte d'agent 04.2, notes de 04.4, stack, chiffres, choix retenus de 02, 01-intro).
  - **(E) enseignement sur l'écosystème** : suit les notes `knowledge/` revues par 020 (architecture du moteur, data model et liaisons, parcours d'une action, Transports 14.1, Erreurs, tableau comparatif de 02 ; tableau des modèles de 03 ; tableau des versions de 04). Quand l'ancien concept n'a pas d'équivalent (`Conversation`, `Transport`, `ActionDelegate`, `addChunk`, `PromptBuilder` → `a2ui_agent` ; `genui_a2a` arrêté sans remplaçant, [ma-package-versions]), la slide le dit en une ligne, sans inventer d'équivalent.
  - **(D) avertissement de chapitre** (02 « daté d'octobre 2026 », 03 « État au 2026-10-31 ») : redaté seulement si toutes les slides du chapitre ont été relues contre leurs `.refs`. Frise de 02 : l'item `is-now` du 26/10 devient un jalon passé, un nouvel `is-now` porte la date du relevé (2026-12-05), l'item `is-future` « a2ui_flutter » devient un jalon passé, et on **ajoute** les jalons de décembre (`genui` arrêté, `a2ui_core` 0.10.0 / `a2ui_flutter` 0.6.0, A2UI v1.0).
- **Exemple générique de 02 (P4)** : l'exemple « Profil » (`root`/`title`/`name`, `/user/name`, catalogue de base), repris par les slides Structure et Data model, reste une **illustration** convertie en v1.0 selon [genui-a2ui-v09-to-v10] : `"version":"1.0"`, catalogue de base v1.0, `"## Profil"` au lieu de `variant`, `{"@path"}` partout (flèche du data model comprise). Le message réel `genesis/v2` va dans « Les choix retenus » ou dans `docs/` seulement. Tout extrait modifié entraîne le recalcul des numéros de ligne cités dans les notes orateur (02, 04) et dans `data-line-numbers`.
- **Correspondances d'API** ([genui-migration-to-a2ui-packages]) : `SurfaceController` → `MessageProcessor<ComponentImplementation>` ; `Surface` → `A2uiSurface` ; `CatalogItem` → `ComponentImplementation` ; `Catalog` → `CatalogImplementation` ; `surfaceUpdates` / `onSubmit` → `model.onSurfaceCreated` / `model.onAction`. Messages ([genui-a2ui-v09-to-v10], pdr-0098) : `"version":"1.0"`, liaisons `{"@path": …}`, `updateDataModel.path` sans `@`, catalogue `…/genesis/v2`, extension A2A `https://a2ui.org/a2a-extension/a2ui/v1.0`.
- **Extraits de code tracés (spec A.7, P3)** : chaque extrait des slides (`<pre>`) et de `docs/flux` (`<script type="text/plain" id="c-…">`) qui montre du code ou du JSON du projet est copié d'un fichier du dépôt ; la ligne qui précède porte un commentaire `<!-- source: … -->`.
  - **sha cité** = `git merge-base HEAD loop` = `ee11c95` (déjà sur `origin/main` ; 025 ne modifie aucun fichier source cité). Jamais un commit de 025 ni la tête de `loop`.
  - **Formes admises** : `source: <chemin>:<début>-<fin> @ ee11c95` ; source multiple `source: A:l-l + B:l-l @ ee11c95` (ex. carte d'agent 04.2 = `backend/agents/internal/quality/profile.json` + `kit/server.go`) ; `…, substitution ${CATALOG_ID} = valeur de GENESIS_CATALOG_ID` ; paquet tiers `source: pub.dev a2ui_flutter 0.6.0 lib/…:l-l` (vérifiable dans `~/.pub-cache`) ; `…, reformaté` pour un JSON remis en forme ; `…, <lignes omises décrites>` quand des lignes entières sont omises sans marque d'élision (ex. « commentaires de doc omis sauf ceux de stop et dispose », 22.13) ; `illustration : d'après [id]` pour un exemple générique hors projet.
  - **Élision** : `// …` en Go/Dart, `…` seul sur sa ligne en JSON ; `...` est conservé dans `docs/flux`. Seules des lignes entières sont omises.
- **Pas de nouvelle slide de fond, pas de changement de plan** : le nombre de slides principales (38) et les débranchements de `slides/README.md` restent ; un débranchement peut perdre ou gagner une ligne de texte, pas une slide. La slide finale (`p05-15`) garde sa place et ses contacts ; son premier temps devient « Depuis le talk » : ce qui a été migré (020 à 024 : Flutter 3.50, `a2ui_core` + `a2ui_flutter`, A2UI v1.0, `gpt-live-1.1` + `openai-go` v4, base de connaissances revérifiée), ce qui reste (essai réel de `gpt-live-1.1`, Q-97 ; réglages de chevauchement, Q-99). Sans « ce soir », « dernière minute », « PR #9 en cours ». Ton : `slides/STYLEGUIDE.md`, sans slogan ni antithèse.
- **Sources des slides** (`STYLEGUIDE.md` § Sources, P8 b) : `.refs` citent les ids de notes et de PDR à jour. Badges en vigueur : pdr-0093 (Flutter 3.50.1), pdr-0094 (Go 1.27.4, `a2a-go` 2.9.0), pdr-0095 (`material_ui`), pdr-0096 (paquets, D2 à D5), pdr-0097 (`gpt-live-1.1`, avec `.badge--open` Q-97 tant que l'essai réel n'est pas fait), pdr-0098 (fil v1.0). pdr-0018, pdr-0047 et pdr-0090 ne restent qu'en contexte historique.
- **`product/`** : documents `validated` tirés de la fiche → seuls leurs renvois techniques changent (pdr-0017). PDR, `_archive/`, `sources/`, relevés datés, lignes `Q-xx` closes : jamais réécrits. `roadmap.md` reçoit une section « Après le talk » qui renvoie à pdr-0092 et aux fonctionnalités 020 à 025 ; `beyond.md` est relu (pistes faites par 021 à 024 marquées faites, avec la fonctionnalité). `index.yaml` : les ids `genui-*` restent (stables) ; seules les **descriptions** de tâche qui nomment le moteur changent.
- **Tag** : `git tag -a talk-2026-11-12 68345fc -m "Slides jouées au Meetup Flutter Nantes du 2026-11-12"`. `68345fc` est le dernier commit du 2026-11-12 ; `git diff d040b23 68345fc -- slides docs` est vide, donc `slides/` et `docs/` y sont ceux du dernier commit de slides (`d040b23`). La boucle ne pousse pas le tag (`publish.sh` seul publie) : le porteur le pousse (`git push origin talk-2026-11-12`), signalé dans `progress.md`. Que `68345fc` soit bien la version **jouée** reste une hypothèse non confirmée (P8 d) : T50 la signale au porteur avant qu'il pousse le tag. T12 ajoute à `slides/README.md` : « Version jouée le 2026-11-12 : `git checkout talk-2026-11-12 -- slides` » (P8 c).

## Références
- Spec : `specs/025-post-talk-docs-and-slides/spec.md` ; décision : pdr-0092 (décision 3), pdr-0017
- Résultats décrits : pdr-0093 à pdr-0095 (021), pdr-0096 (022), pdr-0097 (023), pdr-0098 (024) ; `specs/020-post-talk-knowledge-refresh/research.md`
- Notes `knowledge/` : [genui-migration-to-a2ui-packages], [genui-a2ui-v09-to-v10], [ma-openai-go-v4-migration], [arch-flutter-3-50-upgrade], [ma-best-practices-review-2026-12]
- `slides/README.md`, `slides/STYLEGUIDE.md`, `product/_conventions.md`

## Risques
- Réécrire de l'historique en croyant corriger → règle « Historique ou état actuel » ; la revue du plan et T80 classent chaque reste.
- Extrait de code réécrit de mémoire, faux → commentaire `source:` obligatoire ; T81 vérifie chaque commentaire contre le fichier au sha cité (algorithme dans `tasks.md`), et que `git diff ee11c95 HEAD -- <chemin>` ne touche pas les lignes citées (ex. commentaires de `docker-compose.yaml` modifiés par T30 et cités par `docs/flux` : `c-v-conf`, `c-v-overlapcfg`).
- Deck cassé (HTML, fragments, numérotation, débordement) → `npm --prefix slides run build` après chaque tâche de slides ; `gate.sh --full` ne construit ni les slides ni `docs/` : T82 (capture CDP de toutes les slides modifiées, contrôle de débordement) est le seul garde.
- Id de note cité par les slides ou `docs/` disparu → T41 ne renomme rien ; T84 résout chaque `[id]`.
- Chiffres du projet faux après T40 et T41 → T45 recompte en dernier ; T80 refait le recompte.
- Lien interne cassé dans `docs/` → T83 : `href`/`src` relatifs et ancres, chemins du dépôt cités (liens GitHub `blob`/`tree`, tableaux `files`/`code` après expansion de `O`, `A`, `P`, `S`) présents dans `git ls-files`.
- Doc touchée côté Go (`doc.go`, compose) qui casse la porte (tests du compose, `check-compose.sh`) → `gate.sh --unit go` après T30 ; `gate.sh --full` en Vérification.
- Publication avant l'essai réel de 023, ou emportée par une autre publication → publication gelée depuis `loop`, T91 avant `publish.sh` (ci-dessus).

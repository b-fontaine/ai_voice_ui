# 025 — État

- **Étape** : Rédiger (prochaine : T12)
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
| 2026-12-05 | Rédiger, T05 | Tag local annoté `talk-2026-11-12` → `68345fc` (diff `slides`/`docs` avec `d040b23` vide ; à pousser par le porteur). Balayage de départ (trois motifs) et inventaire par slide (64 feuilles : H 5, D 3, P 24, E 28, 4 inchangées ; 90 lignes trouvées dans les slides, toutes rattachées) collés ci-dessous. Écarts hors recherche, vérifiés dans `knowledge/` : AG-UI en 1.0 depuis le 2026-09-17 ([proto-agui-overview]) alors que les slides 17 et 24 disent « pré-1.0 » ; `gemini-4-live` ([gemini-live-models]) au lieu de `gemini-3.8-live` (slide 21) ; `theme` de `createSurface` absent en v1.0 (slide 34) ; « GenUI » pour le rendu en 3, 29 et 31. Deux extraits du projet sans `source:` (22.13, 25). | `status.md` § Balayage de départ, § Inventaire |
| 2026-12-05 | Rédiger, T10 | `02-genui.html` : 14 slides (6 à 18, 14.1), aucune ajoutée ni retirée. Avertissement de chapitre redaté au 2026-12-05 (slides 7 à 18 relues contre leurs `.refs`). Frise : jalons 11/2026 (`a2ui_flutter` 0.1.0) et 12/2026 (`a2ui_flutter` 0.6.0 + `a2ui_core` 0.10.0, `genui` arrêté), nouvel `is-now` (A2UI v1.0 courante). Moteur redessiné (`MessageProcessor`, `SurfaceModel`, `A2uiSurface`, `CatalogImplementation`) ; Transport, Conversation, `addChunk`, `ActionDelegate`, `genui_a2a` dits sans équivalent. Exemple « Profil » en v1.0 (illustration). Slide 14 : vrai composant du projet, `bound_item.dart:41-77 @ ee11c95` ; slide 18 : message réel `act1-kpi.jsonl:2 @ ee11c95, reformaté`, pdr-0096 et pdr-0098. AG-UI 1.0 en 17. Mesures du 29/10 et du 31/10 nommant leur pile. Restes de la recherche : 22 lignes, 17 historiques (frise, mesures datées, `genesis/v1` pour le rejeu), 5 justifiées (lignes « sans équivalent », différences v0.9 → v1.0, branche v0.9 du code cité). À noter : date exacte de l'arrêt de `genui` inconnue (placé en 12/2026, date du relevé) ; date de `a2ui_flutter` 0.1.0 (04/11) lue sur l'API pub.dev, pas dans `knowledge/` (T41). | `npm --prefix slides run build` OK ; captures CDP des slides 8 à 18 et 14.1 sans débordement (sous-agent) |
| 2026-12-05 | Rédiger, T20 | `docs/index.html` (A2UI 1.0, `a2ui_core`/`a2ui_flutter`, catalogue `genesis/v2`) et `docs/flux/index.html` : couloir « Moteur A2UI » (décodage `a2ui_core`, contrôle Dart, `MessageProcessor` en `strict` via `GenesisEngine`, `CatalogImplementation`/`ComponentImplementation`, `A2uiSurface`, `{"@path"}`) ; voix en `gpt-live-1.1` et `openai-go` v4, essai réel non fait dit sobrement (repli `gpt-live-1`) ; mesures du 31/10 nommant leur pile ; pied de page redaté (`ee11c95`), `genesis/v1` pour le rejeu seulement. 53 extraits régénérés depuis `git show ee11c95` avec `source:` ; `c-g-bound` (genui) → `a2ui_flutter` 0.6.0 `lib/src/node_view.dart:46-174` ; JSON « reconstitués » remplacés par des copies réelles (`c-v-env`, `c-v-interrupted`, `c-v-a2ui`, `c-a-plan`). Quatre extraits citent `docker-compose.yaml` à `ee11c95` (`c-v-conf`, `c-v-overlapcfg`, `c-a-run`, `c-a-gw`) : à revérifier en T81 après T30. Restes de la recherche : historiques (mesures du 31/10, pied de page) ou justifiés (`boundCatalogItem` = nom réel de la fabrique, ancres `#genui`, « Flux GenUI » = concept). Corrigé en plus (session principale) : bug antérieur d'`animate()`, index négatif si l'horodatage de `requestAnimationFrame` précède `t0` (`Math.max(0, …)`). | `t20-links.py` : 0 problème ; `t20-sources.py` : 53/53 conformes (relancés par la session principale) ; `node --check` et parcours headless sans erreur (sous-agent) |
| 2026-12-05 | Rédiger, T30 | Recherche de départ : 4 occurrences seulement (README des contrats) ; d'autres passages faux trouvés à la lecture. `README.md` : rendu par `a2ui_core`/`a2ui_flutter` (A2UI v1.0) ; statut « cadrage J0, pas de code » remplacé par le talk joué et la pile du 2026-12-05 (versions vérifiées dans `pubspec.yaml`/`go.mod`, PDR 0093 à 0098, `gpt-live-1.1` non validé en réel, Q-97) ; carte du dépôt complétée (`apps/`, `packages/`, `backend/`, `contracts/`, `testing/`, `tools/demo/`, `slides/`, `docs/`) ; section « Lancer ». `contracts/a2ui/genesis/v1/README.md` : bandeau « catalogue v0.9 conservé pour le rejeu » (pdr-0098). `v2/README.md` : identifiant configurable (pdr-0055, pdr-0098) au lieu de « provisoire, Q-44 ». `backend/orchestrator/config/README.md` : consigne écrite pour `gpt-live-1`, défaut non essayé (Q-97, Q-99) ; chemin de `phrases.fr.json` corrigé. `.env.template` : trois commentaires (repli `VOICE_MODEL=gpt-live-1`). `docker-compose.yaml` : lignes 9 et 10 remplacées sur place (aucune ligne ajoutée ni retirée). Déjà à jour : `Taskfile.yml`, `backend/agents/doc.go`, `apps/genesis_widgetbook/README.md`, `specs/README.md`, `specs/_templates/*`. **Laissés** : commentaires du compose lignes 58 (« provisoire … Q-68 », tranchée par pdr-0067) et 82 (« à régler en répétition, Q-80 », tranchée par pdr-0091 ; Q-99 ouverte), dans la plage 55-98 que `docs/flux` cite à `ee11c95` : à corriger avec le recalage de l'extrait `c-v-conf`, hors 025 (T50). Restes : historiques (README v1 l.8, config README l.15) ou justifiés (rejeu v0.9, repli `gpt-live-1`, « GenUI » = domaine de `knowledge/` et onglet du guide). | `gate.sh --unit go` vert, 10 contrôles (`.omc/state/loop/gates/20261205-034132-unit-go.log`) ; `backend/check-compose.sh` OK (sous-agent) |
| 2026-12-05 | Rédiger, T11 | `03-realtime-voice.html` : avertissement de chapitre redaté au 2026-12-05 (toutes les slides de 03 relues contre leurs `.refs`) ; tableau des modèles relevé le 04/12 (`gpt-live-1.1`, `gemini-4-live`), ligne Genesis avec pdr-0097 et `.badge--open` Q-97 ; mesures et répétitions (19, 22.1, 22.3, 22.4, 22.5, 22.7, 22.10, 22.11) nommant `gpt-live-1` ; réglages de chevauchement à rejuger (Q-99) ; Gemini 16/24 kHz, `languageCode` ; correction de fond : `response.cancelled` (faux) → `response.done` (cancelled) en 22.4 ; mode `decisions` non adopté (note). `04-a2a-multi-agent.html` : rendu `a2ui_flutter`, AG-UI 1.0 depuis le 17/09/2026, A2UI par l'app-channel (24) ; carte d'agent 25 recopiée du projet (`profile.json:1-10 + kit/server.go:26 + :88-91 @ ee11c95`), A2A v1.0.1, `a2a-go` 2.9.0 ; spike SP-03 (26.1, 26.3, 26.4) daté, « `genui_a2a` arrêté sans remplaçant » ; illustrations marquées (26.1, 26.9). Extrait 22.13 : l'ancien avait des commentaires de fin de ligne inventés, remplacé par la copie réelle (`voice_transport.dart:27-51`). Forme de `source:` « …, <lignes omises décrites> » ajoutée au plan. Restes : 24 lignes, historiques (mesures datées, repli `gpt-live-1`, spike) sauf `invoke_agent genui` (nom de span de l'illustration, justifié). Pour T41 : [rt-barge-in] cite encore `response.cancelled`. | `npm --prefix slides run build` OK ; `t11-pre-sources.py` : 4/4 extraits des slides conformes (relancé par la session principale) ; captures CDP de 21, 22.4 à 22.13, 24, 25, 26.1, 26.3, 26.4, 26.9 sans débordement (sous-agent) |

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

## Balayage de départ (T05, trois motifs de `plan.md`, lignes par fichier)
```
slides/docs/dépôt:
docs/index.html:3
slides/src/sections/01-intro.html:2
contracts/a2ui/genesis/v1/README.md:1
slides/README.md:1
slides/src/sections/03-realtime-voice.html:5
slides/src/sections/02-genui.html:50
slides/STYLEGUIDE.md:1
slides/src/sections/05-project.html:20
contracts/a2ui/genesis/v2/README.md:3
slides/src/sections/04-a2a-multi-agent.html:13
docs/flux/index.html:44
product (hors pdr, _archive, sources):
product/_conventions.md:1
product/README.md:6
product/index.yaml:2
product/architecture/app-channel-contract.md:8
product/architecture/quality.md:5
product/architecture/overview.md:4
product/functional/glossary.md:3
product/architecture/llm-composer.md:1
product/functional/nfr.md:2
product/architecture/replay.md:4
product/architecture/frontend.md:10
product/architecture/stage-runtime.md:3
product/architecture/security.md:4
product/functional/index.yaml:4
product/architecture/design-system.md:1
product/architecture/stack.md:26
product/functional/requirements.md:1
product/architecture/frontend-screen.md:8
product/functional/catalog.md:5
product/architecture/agents-protocols.md:8
product/architecture/index.yaml:4
product/functional/mockups.md:2
product/architecture/backend.md:10
product/functional/dataset-acts.md:2
product/roadmap/index.yaml:1
product/roadmap/spikes.md:9
product/roadmap/beyond.md:2
product/roadmap/backend-production-plan.md:4
product/decisions/index.yaml:20
product/roadmap/backlog.md:7
product/roadmap/open-questions.md:17
product/roadmap/roadmap.md:12
knowledge (total fichiers / occurrences):
113 fichiers, 725 lignes
```

## Inventaire par slide (T05)
### T05 — Inventaire par slide (025), `slides/src/sections/01` à `05`

Relevé du 2026-12-05 sur `feat/025-post-talk-docs-and-slides` (HEAD `531b64f`), lecture seule. Numérotation de `slides/README.md` : 38 slides principales, débranchements `14.1`, `22.1`–`22.13`, `26.1`–`26.9`, `31.1`, `33.1`, `35.1`. Les `<section data-start-indexv="0">` ne sont que des piles : seules leurs feuilles sont listées.

Conventions de la table :
- « Occ. » = lignes trouvées par les motifs A/B/C de `plan.md` § Recherche de balayage, avec leur numéro de ligne (`L…`). Les ids `genui-*` des `.refs` ne sont pas comptés : le motif C les exclut.
- `.refs ≥ 12-04` = ids cités en `.refs` dont le champ `updated:` vaut 2026-12-04 ou plus. Résolution : `grep -rlE "^id: <id>$" knowledge product`, ou `product/decisions/pdr-NNNN-*.md` pour un `pdr-NNNN` nu. Les chemins `product/sources/…`, `specs/…` et `tools/…` n'ont pas d'id : non résolus.
- ⓛ = note orateur qui cite des numéros de ligne d'un extrait ; `<pre>` = extrait de code.
- Repères de version actuels : `a2ui_core` 0.10.0 + `a2ui_flutter` 0.6.0 (pdr-0096) ; fil A2UI v1.0 et catalogue `genesis/v2` (pdr-0098) ; extension A2A `https://a2ui.org/a2a-extension/a2ui/v1.0` (`backend/agents/internal/kit/server.go:26` @ ee11c95) ; `gpt-live-1.1` (pdr-0097, Q-97 ouverte) ; `openai-go/v4 v4.2.0` ; Flutter 3.50.1 (pdr-0093) ; Go 1.27.4 et `a2a-go/v2 v2.9.0` (pdr-0094) ; `flutter_webrtc 1.7.0` ; `widgetbook 4.0.0-beta.15`.

## 01-intro.html (176 lignes)

| Fichier | N° | id ou titre (h2) | lignes | Classe | À changer | `.refs` ≥ 2026-12-04 |
|---|---|---|---|---|---|---|
| 01-intro | 1 | Couverture « Genesis Canvas » (h1) | 7-25 | H | Rien : la date du meetup est un fait daté, et les badges sont génériques. | — (pas de `.refs`) |
| 01-intro | 2 | `p01-actes` Trois actes et un rejeu | 28-68 | H | Rien sur le fond : les répétitions du 31/10 au 11/11 sont datées. La règle H demande de nommer la pile mesurée. La l. 58 « Sept répétitions… » et la note l. 65 ne la nomment pas : T12 doit dire si elle ajoute « `gpt-live-1`, `genui` 0.10.4 ». Occ. 0. | aucune (pdr-0004…0081 ≤ 10-31) |
| 01-intro | 3 | Vue d'ensemble de l'architecture | 71-98 | P | **L76** : nœud « Agent vocal `gpt-live-1` » → `gpt-live-1.1` avec `.badge--open` Q-97 (plan P7). Le nœud l. 82 « GenUI / widgets Flutter » (majuscules, donc hors motif C) désigne le rendu, qui passe maintenant par `a2ui_flutter` : à vérifier. La flèche « A2UI » l. 81 ne porte pas de version (sans objet). Note l. 91 : « ce soir ». Occ. 1 (L76). | genui-a2ui-security (12-05), ma-target-architecture (12-04), p-ar-overview (12-05) |
| 01-intro | 4 | L'orateur, le projet | 101-143 | P (note mixte H) | Note **L138** : « Choix retenus : A2UI v0.9 pour l'interface, OpenAI gpt-live-1 pour la voix » → fil v1.0 (pdr-0098) et `gpt-live-1.1` (pdr-0097, Q-97). Notes l. 139-140 (« Au 31 octobre… », « du 31/10 au 11/11 ») : H, à garder. Occ. 1 (L138). | p-ar-security (12-05) |
| 01-intro | 5 | Cas d'usage : Release Copilot | 146-176 | — | Rien. Occ. 0. | aucune |

## 02-genui.html (568 lignes)

| Fichier | N° | id ou titre (h2) | lignes | Classe | À changer | `.refs` ≥ 2026-12-04 |
|---|---|---|---|---|---|---|
| 02-genui | 6 | Chapitre « GenUI & A2UI » | 5-16 | D | Note **L12** : « le moteur genui ». Note **L13** : « genui est en alpha et A2UI en pré-1.0 : … daté d'octobre 2026 ». L'avertissement est faux depuis que `genui` est arrêté et A2UI v1.0 `current` ([genui-overview], [genui-a2ui-v1-rc]). Règle D : on ne le redate qu'une fois toutes les slides 7-18 relues contre leurs `.refs`. Occ. 2. | — (pas de `.refs`) |
| 02-genui | 7 | Ce que l'agent génère avec A2UI | 19-55 | E | Rien de daté : le contenu est générique. Relire contre les notes revues le 12-04 (ex. `catalogId` facultatif en v1.0, cf. 14). Occ. 0. | genui-a2ui-overview, genui-overview, proto-a2ui-pointer, ux-genui-catalog-as-ds (toutes 12-04) |
| 02-genui | 8 | Les grandes étapes de GenUI (frise) | 58-108 | D (frise) + H (items passés) | Règle D, frise. L'item `is-now` « Statut au 26/10/2026 · A2UI v0.9.1 · v1.0 en release candidate » (**L89-90**) devient un jalon passé. Un nouvel `is-now` porte la date du 2026-12-05. L'item `is-future` « a2ui_flutter · genui redécoupé » (**L95**) devient passé. Jalons de décembre à ajouter : `genui` arrêté, `a2ui_core` 0.10.0 + `a2ui_flutter` 0.6.0, A2UI v1.0 `current`. Items 03/2024 à 09/2025 (**L75, L84-85**) : H, à garder. **L98** : badges « alpha », « pré-1.0 » et « chaque version mineure de genui casse l'API » à revoir (A2UI v1.0 ; `genui` arrêté). Notes **L104** (passage v0.8→v0.9 : H) et **L106** (« comment le paquet genui est construit » : la slide suivante change de moteur). `.refs` : [genui-migration-0-10] et [genui-migration-from-0-7] (≤ 10-28) sont historiques ; [genui-migration-to-a2ui-packages] manque. Occ. 9 (L75, 84, 85, 89, 90, 95, 98, 104, 106). | genui-a2ui-overview, genui-a2ui-v1-rc, genui-overview (12-04) |
| 02-genui | 9 | Architecture du package genui (SVG) | 111-193 | E | À refaire selon [genui-architecture], revue le 12-04 : `MessageProcessor<ComponentImplementation>`, `SurfaceModel`, `A2uiSurface`, `CatalogImplementation`, `model.onAction`/`onError`. L'eyebrow **L112** « moteur genui 0.10.x », le h2 **L113** et l'aria-label **L114** nomment l'ancien moteur. Le SVG contient la zone « PACKAGE:GENUI » (l. 125), le nœud Transport / `A2uiTransportAdapter` (**L135**), `SurfaceController` / `handleMessage` (**L137-140**), `addChunk` (**L161**), `A2uiMessage` (**L163**), « Conversation » (l. 150-152, 164) et « clic → onSubmit » (**L174**). `Conversation`, `Transport`, `A2uiTransportAdapter` et `addChunk` n'ont pas d'équivalent dans le moteur (→ `a2ui_agent`) : une ligne le dit, sans équivalent inventé (plan § Contrats E). Notes **L186-190** : `genui`, `addChunk`, `handleMessage`, `sendRequest`, « depuis 0.10, types a2ui_core ». `.refs` : [genui-migration-0-10] (10-26) à remplacer par [genui-migration-to-a2ui-packages]. Occ. 13 (L112, 113, 114, 135, 137, 139, 140, 161, 163, 174, 186, 187, 189). | genui-architecture, genui-user-actions, genui-multiple-surfaces (12-04) |
| 02-genui | 10 | Les messages de l'agent au client | 196-225 | E | `<pre>` JSON **générique** (exemple « Profil », plan P4, `illustration : d'après [genui-a2ui-v09-to-v10]`) à convertir en v1.0. Changer : `"version":"1.0"` (**L200, 203, 207, 208**), catalogue de base v1.0 (**L201**), `"## Profil"` au lieu de `"variant":"h2"` (l. 205), `{"@path":…}` (l. 206), `updateDataModel.value` obligatoire. Eyebrow **L197** et `data-title` **L199** : « A2UI v0.9 ». ⓛ Note l. 219 : « Lignes 1 à 3 / 4 à 7 / 8 / 9 » ; note l. 223 : « Ligne 5 ». À recalculer si l'extrait change. Note **L222** : « genui exige "v0.9" exactement » → sans objet en v1.0. `.refs` : ajouter [genui-a2ui-v09-to-v10] ; [genui-a2ui-messages] est maintenant la référence du fil v0.9 (`previous`). Occ. 8 (L197, 199, 200, 201, 203, 207, 208, 222). | genui-a2ui-messages, genui-a2ui-overview, genui-multiple-surfaces (12-04) |
| 02-genui | 11 | Des composants en liste plate (SVG) | 228-273 | E | Doit rester cohérent avec l'exemple converti de 10 (`root`/`title`/`name`, P4). En v1.0, `createSurface` peut porter `components` d'un coup ([genui-a2ui-v1-rc]). La note l. 270 (« depuis la v0.8 ») est historique. Occ. 0. | genui-a2ui-messages, genui-a2ui-overview, ux-genui-streaming-loading (12-04) |
| 02-genui | 12 | Data model et binding | 276-313 | E | En v1.0 : `{"path": …}` (l. 283, flèche) et `{"path": "/a/b"}` (l. 290) → `{"@path": …}` (P4, flèche du data model comprise). Note l. 307 : « un updateDataModel sans value supprime la clé » → en v1.0, `value: null` explicite. Note **L310** : « La v1.0 RC passe à {"@path"}, que genui 0.10.x ne comprend pas » → v1.0 n'est plus une RC, et le projet parle v1.0. Note l. 309 (« Dans Genesis Canvas… /kpi ») : P, à vérifier contre le fil v1.0. Occ. 1 (L310). | genui-a2ui-client-messages, genui-a2ui-security (12-05), genui-a2ui-v1-rc, genui-data-model, ux-genui-streaming-loading |
| 02-genui | 13 | Le parcours d'une action utilisateur | 316-344 | E (note P + H) | Acteurs « Controller » (l. 322) et « Conversation » (l. 323) ; **L327** `ActionDelegate` (sans équivalent) ; **L329** `onSubmit` → `processor.model.onAction` (`A2uiRendererAction`, [genui-user-actions]). La ligne `action = {…}` (l. 334) suit la note revue. Note l. 340 : « répétition du 31/10… 0,65 s » = H, nommer la pile (`gpt-live-1`, `genui` 0.10.4). Note **L341** : « Sans Conversation, il faut écouter onSubmit » → `onAction`. Occ. 3 (L327, 329, 341). | genui-a2ui-client-messages, genui-a2ui-security (12-05), genui-user-actions |
| 02-genui | 14 | Définir un composant du catalogue | 350-386 | E (illustration) ; plan T10 : « tirée du catalogue de l'app » | `<pre>` Dart **générique** `RiddleCard` (pas du code du projet ; aucun `RiddleCard` dans le dépôt), API `genui` : `CatalogItem(` (**L355**), `dataSchema`/`S.object`, `widgetBuilder`, `BasicCatalogItems.asCatalog().copyWith(newItems:` (**L367-368**). Deux voies, selon T10. (a) Une illustration d'après [genui-custom-catalog-item] : `ComponentImplementation`, `schema`, `builder(context, node, props, buildChild)`, `v0_9.basicCatalog().derive(catalogId:…)` ou l'équivalent v1.0. (b) Le code du projet : `packages/features/canvas/lib/src/catalog/bound_item.dart` (l. 41 et suiv. @ ee11c95). Le `data-title` « catalog_item.dart » suit ce choix. ⓛ Notes l. 380-381 « Ligne 2 / Lignes 3 à 6 / 7 à 11 / 13 et 14 » et l. 383 « Ligne 14 : copyWith sans catalogId » : à recalculer, et le piège change (`derive` exige un `catalogId`). Puce l. 374 : « catalogId : une URI, figée par surface » ; en v1.0 il est facultatif par composant (`@catalogId`). Occ. 3 (L355, 367, 368). | genui-catalog-ids, genui-custom-catalog-item, ux-genui-catalog-as-ds (12-04) |
| 02-genui | 14.1 | Les transports possibles pour A2UI | 389-430 | E | Carte A2A **L405** : « genui_a2a : message/stream sur SSE » ; `genui_a2a` est arrêté sans remplaçant ([genui-a2ui-transports] : aucun paquet `a2ui_*` ne fournit le binding A2A), à dire en une ligne. L'extension A2A impose un **tableau** de messages dans `DataPart.data` ; la note l. 425 dit « une Part par message » (vérifié le 29/10 = H). Carte Texte LLM **L417** : `addChunk` (sans équivalent ; analyse d'un modèle → `a2ui_agent`). Note **L427** : `genui_a2a`. En v1.0, AG-UI est présenté comme le binding standard ([genui-a2ui-transports]) : carte l. 409 à relire. `.refs` : [genui-a2a-connector] (10-29, dépassé). Occ. 3 (L405, 417, 427). | genui-a2ui-transports, proto-a2ui-pointer, proto-agui-overview (12-04) |
| 02-genui | 15 | Injection de prompt et protections | 434-468 | P | Rien de daté : les protections décrites restent valables. Relire contre `genui-a2ui-security` et `p-ar-security` (12-05). Occ. 0. | genui-a2ui-security (12-05), p-ar-security (12-05) |
| 02-genui | 16 | Gestion des erreurs de génération | 471-517 | E (notes H) | SVG « error · VALIDATION_FAILED » : toujours valable ([genui-error-reporting]). Note **L514** : « handleMessage ne lève jamais d'exception : ses erreurs sortent par onSubmit » → `processor.model.onError` (`A2uiRendererError`), validation synchrone et préalable (tout le message est rejeté). Note l. 512 : « Mesuré le 29/10 » = H (pile `genui` 0.10.4) ; « un update orphelin passe en silence » est à revérifier contre la note revue. Occ. 1 (L514). | genui-error-reporting, ux-genui-errors-validation, ux-genui-streaming-loading (12-04) |
| 02-genui | 17 | A2UI et les autres approches (tableau) | 520-545 | E | **L531** : cellule « Flutter natif : genui » → `a2ui_flutter`. **L532** : maturité « v0.9.1 · v1.0 RC » → v1.0 (`current`) ; la cellule AG-UI « pré-1.0 » est fausse ([proto-agui-overview], 12-04 : AG-UI 1.0 publié le 2026-09-17 ; seul le SDK Dart `ag_ui` reste en 0.3.0). Le badge « opinion » reste. Occ. 2 (L531, 532). | proto-a2ui-pointer, proto-agui-overview, proto-mcp-extensions, proto-protocol-map (12-04) |
| 02-genui | 18 | Les choix retenus pour la démo | 548-568 | P | **L552** : « A2UI "v0.9", genui 0.10.4 figé, pdr-0018 » → paquets pdr-0096, fil v1.0 pdr-0098. **L553** : catalogue `genesis/v1` → `genesis/v2` (toujours 6 composants : `contracts/a2ui/genesis/v2/catalog.json`) ; `genesis/v1` est conservé pour le rejeu v0.9. **L558** : « genui_a2a hors de l'app » (pdr-0045 en vigueur, mais `genui_a2a` est arrêté). **L559** `.refs` : `pdr-0018` (remplacée) → pdr-0096, pdr-0098. Note **L562** : « "v0.9" et genui 0.10.4 … décision contrainte ». Note l. 564 : répétitions = H, nommer la pile. Le message réel `genesis/v2` peut aller ici (plan P4). Occ. 5 (L552, 553, 558, 559, 562). | pdr-0018 (12-04, remplacée), p-ar-llm-composer (12-05), p-fn-catalog (12-05) |

## 03-realtime-voice.html (617 lignes)

En-tête l. 1-10 : commentaire « État au 2026-10-31 » ; le redater relève de la règle D.

| Fichier | N° | id ou titre (h2) | lignes | Classe | À changer | `.refs` ≥ 2026-12-04 |
|---|---|---|---|---|---|---|
| 03-realtime-voice | 19 | Chapitre « Temps réel & voice-to-voice » | 12-23 | D | Note **L20** : « ⚠ Ces API bougent très vite (gpt-live-1, Gemini 3.8 Live) : … état relevé fin octobre 2026 ». À redater, une fois le chapitre relu, avec `gpt-live-1.1` et `gemini-4-live` ([rt-gemini-live-models] : 3.8 = génération précédente). Occ. 1 (L20). | — |
| 03-realtime-voice | 20 | Cascade ou voice-to-voice natif | 26-64 | E | Rien de daté. Note l. 62 « fin octobre » à aligner sur la date de D. Occ. 0. | rt-gemini-audio-vad, rt-gpt-live-overview (12-04) |
| 03-realtime-voice | 21 | Panorama des modèles temps réel (tableau) | 67-92 | E (tableau) + P (l. 82) | Eyebrow l. 68 : « État relevé fin octobre 2026 ». **L75** : modèle `gpt-live-1` → `gpt-live-1.1` ([rt-gpt-live-overview], [rt-openai-realtime-vs-live] : `gpt-live-1` déprécié) ; `gemini-3.8-live` → `gemini-4-live` (stable depuis le 2026-12-02, [rt-gemini-live-models]). **L82** (P) : « Genesis Canvas : gpt-live-1 · pdr-0012 » → `gpt-live-1.1` (pdr-0097) avec `.badge--open` Q-97. Notes : **L86** (« gpt-live-1 n'est pas un modèle Realtime… ?model=gpt-live-1 ») ; l. 87, prix 0,05 $/min (toujours vrai ; standby 0,02 $/min nouveau, à voir) ; l. 88, « gemini-3.8-live défaut… Firebase au 20 octobre » (la note revue dit que ni 4 ni 3.8 ne sont dans Firebase AI Logic) ; l. 89, SP-02 du 29/10 = H. `.refs` : ajouter pdr-0097. Occ. 3 (L75, 82, 86). | pdr-0012 (12-05), rt-gemini-function-calling, rt-gemini-live-models, rt-gpt-live-overview, rt-openai-realtime-vs-live (12-04) |
| 03-realtime-voice | 22 | WebRTC ou WebSocket pour l'audio | 98-123 | E | Rien de daté repéré ; à relire contre `rt-latency` et `perf-audio-latency` (12-04). Occ. 0. | perf-audio-latency, rt-latency (12-04) |
| 03-realtime-voice | 22.1 | Relais SDP par le backend (séquence) | 126-152 | E (note P/H) | Séquence toujours conforme ([rt-gpt-live-webrtc-session] relue le 12-04 : collecte ICE, timeout 10 s). Note l. 149 : « Création ≈ 1 s au spike » = H. Occ. 0. | rt-gpt-live-lifecycle, rt-gpt-live-sideband, rt-gpt-live-webrtc-session (12-04) |
| 03-realtime-voice | 22.2 | Clés longue durée côté serveur | 155-184 | E | À relire contre [rt-gemini-ephemeral-tokens] (12-04) : valeurs `uses`, 30 min / 1 min. La ligne « Firebase AI Logic » (l. 166) est à vérifier : la Live API y est en Preview, sans modèle 3.8/4. Occ. 0. | pdr-0012 (12-05), rt-gemini-ephemeral-tokens (12-04) |
| 03-realtime-voice | 22.3 | Cycle de vie d'une session | 187-236 | E (note H) | Note l. 232 : « au spike, expires_at valait 2 h » = H, mesuré sur `gpt-live-1` ; la note revue précise « non vérifié sur `gpt-live-1.1` ». Événements à relire contre [rt-gpt-live-lifecycle]. Occ. 0. | rt-gpt-live-lifecycle, rt-gpt-live-session-config, rt-graceful-close (12-04) |
| 03-realtime-voice | 22.4 | VAD et barge-in selon le fournisseur | 239-265 | E (cellule H) | Cellule « ≈ 0,6 à 1 s (mesuré) » (l. 249) et note l. 260 : SP-02 = H, sur `gpt-live-1`, pile à nommer. Colonne Gemini à relire contre [rt-gemini-audio-vad]. Occ. 0. | rt-gemini-audio-vad, rt-openai-realtime-vs-live (12-04) |
| 03-realtime-voice | 22.5 | Écho et auto-interruption | 268-319 | H + P | Répétitions du 31/10 au 11/11 = H (pile à nommer : `gpt-live-1`). Avec `gpt-live-1.1`, les réglages sont à rejuger : Q-99. Aucune note revue. Occ. 0. | aucune |
| 03-realtime-voice | 22.6 | Les leviers d'action | 322-346 | E | KPI « 800 ms accusé vocal (exemple doc) » et puces à relire contre [rt-latency] (12-04, WARP ajouté). Note l. 343 : « Le p90 de NFR-01 n'est pas encore chronométré » à vérifier dans `product/`. Occ. 0. | perf-audio-latency, rt-gemini-audio-vad, rt-latency (12-04) |
| 03-realtime-voice | 22.7 | Délégation des outils au backend (SVG) | 349-408 | E + P | SVG **L371** : nœud `gpt-live-1` → `gpt-live-1.1` (badge Q-97 si présenté comme actuel). [rt-gpt-live-delegation] revue : un mode `decisions` existe, et les types de délégation sont renommés dans `openai-go` v4 (la slide ne les cite pas). Notes l. 402 (« 500 tokens » : toujours vrai) et l. 404 (« Mesuré au spike ≈ 1 s » = H). Occ. 1 (L371). | rt-gpt-live-delegation, rt-gpt-live-sideband, rt-tool-calling-voice (12-04), p-ar-backend (12-05) |
| 03-realtime-voice | 22.8 | Délégation et accusés vocaux (tableau) | 411-438 | E | Tableau `responses` / `client` ; la note revue ajoute un 3ᵉ mode `decisions` (guide séparé). Une ligne au plus, ou rien. Occ. 0. | rt-gpt-live-delegation (12-04) |
| 03-realtime-voice | 22.9 | Quatre façons de faire taire l'IA | 441-475 | P (notes H) | Rien de daté dans le corps ; Q-79/Q-87 closes le 11/11 = H. Réglages faits sur `gpt-live-1` (Q-99). Occ. 0. | aucune |
| 03-realtime-voice | 22.10 | Couper la parole en parlant | 478-506 | P | l. 496 : « Sept variables VOICE_OVERLAP_*… réglages confirmés en répétition » ; confirmés sur `gpt-live-1`, à rejuger sur `gpt-live-1.1` (Q-99, plan « ce qui reste »). Note l. 501 : « GPT-Live coupe sa voix 0,6 à 1 s » = mesure SP-02. Occ. 0. | aucune |
| 03-realtime-voice | 22.11 | Ce qu'on a mesuré, ce qui restait ouvert | 509-537 | H | Daté (eyebrow « 31/10/2026 »). Garder, en nommant la pile mesurée (« `gpt-live-1`, `genui` 0.10.4 », règle H). Occ. 0. | aucune (pdr-0081 10-31) |
| 03-realtime-voice | 22.12 | Leçons d'un widget vocal antérieur | 540-584 | — (E stable) | Rien. Occ. 0. | rt-graceful-close, rt-provider-abstraction (12-04) |
| 03-realtime-voice | 22.13 | Les ports de la voix, tels que livrés | 587-616 | P | `<pre>` Dart = **code du projet** : `packages/features/voice_session/lib/src/model/voice_transport.dart:27-50` (@ ee11c95, commentaires de doc omis). Pas de commentaire `<!-- source: … -->` : à ajouter (spec A.7, P3) ; le contenu correspond toujours. ⓛ Note l. 610 : « Lignes 2-3 / 4-5 / 6-7 ». Occ. 0. | rt-graceful-close, rt-provider-abstraction (12-04), p-ar-frontend (12-05), pdr-0012 (12-05) |

## 04-a2a-multi-agent.html (611 lignes)

| Fichier | N° | id ou titre (h2) | lignes | Classe | À changer | `.refs` ≥ 2026-12-04 |
|---|---|---|---|---|---|---|
| 04-a2a | 23 | Chapitre « A2A & architectures multi-agents » | 8-19 | — | Note l. 15 : « tels qu'ils sont documentés fin 2026 » (sans conséquence). Occ. 0. | — |
| 04-a2a | 24 | Les protocoles et leurs rôles (SVG) | 22-103 | E | SVG **L42** : « micro · rendu genui » → rendu `a2ui_flutter` (ou « rendu A2UI »). Note **L98** : « AG-UI… encore pré-1.0 » est faux ([proto-agui-overview] 12-04 : 1.0 depuis le 2026-09-17). Note l. 97 : MCP 2026-07-28 toujours la version courante. Occ. 2 (L42, L98). | proto-a2a-overview, proto-agui-overview, proto-mcp-overview, proto-protocol-map (12-04) |
| 04-a2a | 25 | A2A : l'Agent Card (plan « 04.2 ») | 106-149 | P (carte) + E (badges, puces) | `<pre>` JSON = **code du projet**, carte de l'agent Qualité, abrégée. Source multiple : `backend/agents/internal/quality/profile.json` + `backend/agents/internal/kit/server.go` @ ee11c95. Pas de commentaire `source:`. **L125** : `"…/a2ui/v0.9"` → `…/a2ui/v1.0` (`kit/server.go:26`). Badge l. 109 « A2A v1.0.0 » : [proto-a2a-overview] donne v1.0.1 comme dernière release. ⓛ Notes l. 143 (« Lignes 2 et 3 / 4 à 7 / 8 à 10 ») et l. 144 (« Lignes 11 à 13… ligne 12 ») : à recalculer si l'extrait change. Note l. 145 : « a2a-go v2 », version à préciser (2.9.0, pdr-0094). Occ. 1 (L125). | proto-a2a-agent-card, proto-a2a-dart-sdk, proto-a2a-overview (12-04), p-ar-backend (12-05) |
| 04-a2a | 26 | La Task : une machine à états | 156-216 | — | Rien. Occ. 0. | aucune (proto-a2a-task-lifecycle 10-26) |
| 04-a2a | 26.1 | Message, Part & Artifact (plan « 04.4 ») | 219-262 | E (extrait) + P (notes) | `<pre>` JSON « Message A2A v1.0 » = **illustration générique** (pas du projet) : marquer `illustration : d'après [proto-a2a-message-parts-artifacts]`. ⓛ Note l. 256 : « Lignes 2 et 3 / Ligne 5 / Lignes 6 et 7 ». Note **L257** : « chaque message A2UI v0.9 dans une Part data » → v1.0 (et vérifier « un message par Part » contre l'extension, qui veut un tableau). Note **L258** : « au spike, genui_a2a (A2A v0.3)… » = H (SP-03), à garder en le datant. Occ. 2 (L257, 258). | proto-a2a-go-v03-compat, proto-a2a-message-parts-artifacts (12-04) |
| 04-a2a | 26.2 | Suivre une Task : SSE ou webhook | 265-299 | P + E | Rien de versionné. La séquence décrit nos agents (toujours vrai). Occ. 0. | p-ar-backend (12-05) |
| 04-a2a | 26.3 | Bindings et versions d'A2A | 302-342 | E + H (panneau spike) | Panneau « Vécu en spike (SP-03) » : **L326** « genui_a2a parle v0.3 » = H. Ajouter au besoin que `genui_a2a` est arrêté ([proto-a2a-go-v03-compat] porte un bandeau « dépassé le 2026-12-04 pour le client »). Tableau des versions d'A2A à relire contre [proto-a2a-bindings] (`v1.1.0-rc` non publié). Occ. 1 (L326). | proto-a2a-bindings, proto-a2a-go-v03-compat, proto-a2a-overview (12-04) |
| 04-a2a | 26.4 | Agent Go et client genui_a2a (spike SP-03, plan « 04.6 bis ») | 344-373 | H | Garder, historique et daté (eyebrow « 29/10/2026 »). **L346** (h2), **L348** (« genui 0.10.4 · genui_a2a 0.10.1 »), **L350** (« a2a-go v2.7.0 ») et **L364** (badge pdr-0045, « genui_a2a hors de l'app ») sont les versions du spike : à garder. Une mention « paquet arrêté depuis » est permise (plan H). Notes **L367-368** : H. `.refs` : `specs/001-sp-03-a2a-go-genui` est un chemin ; [genui-a2a-connector] (10-29) est historique. Occ. 6 (L346, 348, 350, 364, 367, 368). | proto-a2a-go-v03-compat (12-04) |
| 04-a2a | 26.5 | L'authentification dans A2A | 376-413 | E | Rien de daté. Note l. 408 : « SDK Dart communautaire a2a », toujours vrai ([proto-a2a-dart-sdk] 12-04 : `a2a` 4.3.1, v0.3). Occ. 0. | proto-a2a-agent-card, proto-a2a-dart-sdk (12-04), p-ar-security (12-05) |
| 04-a2a | 26.6 | Patterns multi-agents et voix | 416-440 | E (notes H) | Notes l. 436-437 : banc du composeur et répétitions = H. Occ. 0. | p-ar-backend (12-05) |
| 04-a2a | 26.7 | Où tourne chaque agent (SVG) | 443-524 | E | Le SVG l. 481 dit « Agent(s) GenUI » (majuscules, hors motif). C'est le patron de [ma-target-architecture] : à garder ou à aligner sur la note revue. Rien de versionné. Occ. 0. | ma-target-architecture, ma-where-to-run-agents (12-04) |
| 04-a2a | 26.8 | Sécurité de bout en bout | 527-572 | P/E | Rien de daté. Le nœud l. 538 dit « GenUI → app » (concept). Occ. 0. | ma-where-to-run-agents (12-04), p-ar-security (12-05) |
| 04-a2a | 26.9 | Observabilité et évaluation | 575-610 | E | `<pre>` plaintext = **illustration générique** (arbre de spans OTel, « mapping : opinion ») : marquer `illustration : d'après [ma-otel-genai-spans]`. **L584** : `invoke_agent genui` est un nom de span générique (agent GenUI), pas le paquet : justifié, ou à renommer. Notes l. 606-607 = H. Occ. 1 (L584). | p-ar-llm-composer, p-ar-quality (12-05) |

## 05-project.html (688 lignes)

En-tête l. 1-7 : commentaire « État décrit : 10/11/2026 (fonctionnalités 000 à 019…) », à redater par T12/T45.

| Fichier | N° | id ou titre (h2) | lignes | Classe | À changer | `.refs` ≥ 2026-12-04 |
|---|---|---|---|---|---|---|
| 05-project | 27 | `p05-00` Genesis Canvas sous le capot | 10-23 | P (chiffres → T45) | Note l. 19 : « Vingt fonctionnalités sont livrées (000 à 019) » → recompte par T45 ; les répétitions du 31/10 au 11/11 = H. Occ. 0. | — |
| 05-project | 28 | `p05-01` L'écran et ses six zones | 26-81 | P | Rien de versionné ; « 6 composants » (l. 63) toujours vrai (`genesis/v2`). Occ. 0. | aucune (p-fn-screen 11-03) |
| 05-project | 29 | `p05-03` Où tourne chaque composant (C4) | 84-167 | P | SVG **L135** : « OpenAI · gpt-live-1 » → `gpt-live-1.1` (Q-97). SVG l. 106-107 : « Rendu GenUI / catalogue genesis » (hors motif) → rendu `a2ui_flutter`, à vérifier. « A2A v1.0 » (l. 152) : juste. Occ. 1 (L135). | p-ar-overview (12-05) |
| 05-project | 30 | `p05-04` Architecture de l'app et du backend | 170-206 | P | **L182** : « genui 0.10.4 · flutter_webrtc 1.6.3 » → `a2ui_core` 0.10.0 · `a2ui_flutter` 0.6.0 · `flutter_webrtc` 1.7.0. **L192** : « Go 1.27.3 · openai-go/v3 v3.90.0 · a2a-go/v2 v2.7.0 » → Go 1.27.4 · `openai-go/v4` v4.2.0 · `a2a-go/v2` v2.9.0. **L196** badges : pdr-0018, pdr-0090 (Flutter 3.47.9) et pdr-0047 (Go 1.27.3), toutes remplacées → pdr-0096/pdr-0098, pdr-0093 (Flutter 3.50.1), pdr-0094 (Go 1.27.4). **L197** `.refs` : pdr-0090 et pdr-0047 → pdr-0093 et pdr-0094 (+ pdr-0095 `material_ui`, + pdr-0097 si le SDK voix est cité). Note **L203** : « A2UI v0.9 avec genui 0.10.4 était la seule combinaison possible » ; Widgetbook 4 toujours en bêta (`4.0.0-beta.15`). Note l. 202 : « package live d'openai-go, encore jeune » (v4). Occ. 5 (L182, 192, 196, 197, 203). | p-ar-backend, p-ar-frontend, p-ar-stack (12-05), pdr-0047, pdr-0090 (12-04, remplacées), di-no-service-locator, ma-backend-sdk-go (12-04) |
| 05-project | 31 | `p05-05` L'orchestrateur et les agents A2A (SVG) | 212-283 | P | SVG **L229** : « gpt-live-1 · voix brise » → `gpt-live-1.1` (Q-97). La voix `brise` reste, hors enum `BuiltInVoice` de `openai-go` v4 (passer par `OfString`, Q-97) : sans effet sur la slide. SVG **L258** : « A2UI v0.9 » → v1.0. SVG l. 262-263 : « Rendu GenUI · catalogue fermé genesis » (hors motif), à vérifier. Occ. 2 (L229, L258). | ma-target-architecture, rt-gpt-live-delegation (12-04) |
| 05-project | 31.1 | `p05-06` Ouvrir la session voix | 286-312 | P | Séquence inchangée ; rien de versionné. Occ. 0. | pdr-0012 (12-05), p-ar-app-channel-contract (12-05), rt-gpt-live-sideband, rt-gpt-live-webrtc-session (12-04) |
| 05-project | 32 | `p05-07` De la demande vocale à la surface | 316-345 | P (notes H) | **L331** : « squelette anticipé, puis A2UI v0.9 » → v1.0. Notes l. 339 (« ≈ 1,8 s ») et l. 342 (sept répétitions) = H, pile à nommer. Occ. 1 (L331). | p-ar-agents-protocols, p-ar-llm-composer (12-05), genui-a2ui-messages, rt-latency (12-04) |
| 05-project | 33 | `p05-08` Du clic à la confirmation vocale | 351-379 | P (+ H) | l. 367 : « 0,65 s après le clic » = mesure du 31/10 (H), pile à nommer. Rien de versionné. Occ. 0. | p-ar-agents-protocols (12-05), genui-user-actions (12-04) |
| 05-project | 33.1 | `p05-09` Journal du flux A2UI et rejeu | 382-408 | P | **L392** : « message A2UI v0.9 » → v1.0 en direct ; le rejeu v0.9 est conservé (pdr-0098, catalogue `genesis/v1` au rejeu) : une ligne de texte au plus. Occ. 1 (L392). | p-ar-replay (12-05), genui-a2ui-messages, genui-multiple-surfaces (12-04) |
| 05-project | 34 | `p05-10` Les risques de sécurité de la démo | 412-435 | P | l. 421 : « `theme` de l'agent ignoré ». En v1.0, `createSurface` n'a plus de `theme` ([genui-a2ui-v1-rc]) : la parade est à reformuler ou à justifier. Occ. 0. | p-ar-security (12-05), genui-a2ui-security (12-05) |
| 05-project | 35 | `p05-12` Docs vivantes et boucle autonome | 441-482 | P (chiffres → T45) | Chiffres l. 449 (272 notes), l. 455 (91 PDR, 88/3, 94 questions, 4 ouvertes) et l. 470 (« 20 fonctionnalités publiées (000 à 019) », « 67 contrôles »), note l. 479 (« recomptés le 10 novembre ») : **T45**, pas T12. Occ. 0. | aucune |
| 05-project | 35.1 | Ce que vous pouvez réutiliser | 485-521 | P (chiffres → T45) | Chiffres l. 491 (272 notes, 12 domaines, 8 ADR), l. 495 (19 FR, 11 NFR, 29 RG, 91 PDR, 94 Q) et l. 499 (6 skills, 4 agents) ; notes l. 516 (220/19/33) et l. 518 (« recomptés le 10 novembre ») : **T45**. Occ. 0. | aucune |
| 05-project | 36 | `p05-13` Budgéter ce genre de projet | 525-567 | H (coûts au 10/11) + E (tarif) | Eyebrow « mesurés… au 10/11/2026 » = H (OpenAI 0,58 €, ≈ 900 $, 18 800 requêtes). **L532** : KPI « voix gpt-live-1, à la seconde » → `gpt-live-1.1` (même tarif 0,05 $/min, [rt-gpt-live-overview] 12-04 ; le standby à 0,02 $/min est nouveau). l. 533 « 15 s minimum » : toujours vrai. `.refs` : `specs/openai-spend.tsv` est un chemin. Occ. 1 (L532). | rt-gpt-live-overview, rt-gpt-live-sideband (12-04) |
| 05-project | 37 | `p05-14` L'essentiel à retenir | 570-614 | P | Rien de versionné dans les cartes ; carte 06 (« ≈ 900 $ ») = H. Note l. 611 : « Chiffres du dépôt recomptés le 10/11 » → T45. Note l. 612 : « une information tombée cette semaine » (lien vers 38). Occ. 0. | genui-overview, ma-target-architecture, rt-gpt-live-overview (12-04), p-ar-security (12-05) |
| 05-project | 38 | `p05-15` Dernière minute, puis vos questions | 616-688 (commentaire l. 616) | P (1er temps réécrit « Depuis le talk ») ; contacts — | Plan § Contrats : le premier temps devient « Depuis le talk ». **L616** : commentaire « Dernière minute (genui remplacé) ». h2 l. 621 et eyebrow l. 620 : « Dernière minute », « relevé… 11/11/2026 ». **L626** : titre « genui est remplacé par… ». **L633** : « protocole A2UI v0.9 ». **L635** : « cette démo, ce soir : genui 0.10.4 figé pdr-0018, migration après le talk ». **L642** : `SurfaceController` → `MessageProcessor`. l. 647 : « PR #9 proposée ». l. 674 : « PR #9 en cours » (à retirer, plan). **L678** `.refs` : `pull/9` et `[pdr-0018-a2ui-v09-genui-0-10-4]` (remplacée) → pdr-0093 à pdr-0098 et [genui-migration-to-a2ui-packages]. Notes **L680-683** : « genui », « ce soir », « je la regarderai après ce talk » ; l. 684 : dates de novembre. Contenu attendu (plan) : migré = Flutter 3.50, `a2ui_core` + `a2ui_flutter`, A2UI v1.0, `gpt-live-1.1` + `openai-go` v4 (badge Q-97), base revérifiée ; reste = essai réel (Q-97), chevauchement (Q-99). Panneaux orateur et QR (l. 650-676) : inchangés, sauf l. 674. Occ. 9 (L616, 626, 633, 635, 642, 678, 680, 682, 683). | genui-overview (12-04), pdr-0018 (12-04, remplacée) |

## Extraits de code (`<pre>`) : récapitulatif

| Slide | Extrait | Nature | Source probable | Notes orateur à numéros de ligne |
|---|---|---|---|---|
| 10 | JSON flux A2UI v0.9 | illustration générique (exemple « Profil ») | `illustration : d'après [genui-a2ui-v09-to-v10]` (P4) | ⓛ l. 219 et l. 223 |
| 14 | Dart `RiddleCard` (`CatalogItem`) | illustration générique (API `genui`) | [genui-custom-catalog-item], ou le projet : `packages/features/canvas/lib/src/catalog/bound_item.dart:41-…` | ⓛ l. 380-381 et l. 383 |
| 22.13 | Dart `VoiceTransport` | **projet** | `packages/features/voice_session/lib/src/model/voice_transport.dart:27-50 @ ee11c95` (doc omise) | ⓛ l. 610 |
| 25 | JSON Agent Card Qualité | **projet** (abrégé) | `backend/agents/internal/quality/profile.json` + `backend/agents/internal/kit/server.go` @ ee11c95 | ⓛ l. 143-144 |
| 26.1 | JSON Message A2A v1.0 | illustration générique | [proto-a2a-message-parts-artifacts] | ⓛ l. 256 |
| 26.9 | Arbre de spans OTel | illustration générique (opinion) | [ma-otel-genai-spans] | — |

Aucun extrait ne porte aujourd'hui de commentaire `<!-- source: … -->`.

## Totaux

**Slides feuilles par classe principale.** Il y a 64 feuilles : 38 slides principales et 26 de débranchement (14.1 ; 22.1 à 22.13 ; 26.1 à 26.9 ; 31.1 ; 33.1 ; 35.1). Une slide mixte est comptée dans sa classe principale : 22.5 et 26.2 en P, 26.8 en E.

| Classe | 01 | 02 | 03 | 04 | 05 | Total |
|---|---|---|---|---|---|---|
| H | 2 (1, 2) | 0 | 1 (22.11) | 1 (26.4) | 1 (36) | **5** |
| D | 0 | 2 (6, 8) | 1 (19) | 0 | 0 | **3** |
| P | 2 (3, 4) | 2 (15, 18) | 4 (22.5, 22.9, 22.10, 22.13) | 2 (25, 26.2) | 14 (toutes sauf 36) | **24** |
| E | 0 | 10 (7, 9 à 14, 14.1, 16, 17) | 10 (20, 21, 22, 22.1 à 22.4, 22.6 à 22.8) | 8 (24, 26.1, 26.3, 26.5 à 26.9) | 0 | **28** |
| — | 1 (5) | 0 | 1 (22.12) | 2 (23, 26) | 0 | **4** |
| Feuilles | 5 | 14 | 17 | 13 | 15 | **64** |

**Slides avec un changement concret** (occurrence de recherche ou fait revu) : 3, 4, 6, 8, 9, 10, 12, 13, 14, 14.1, 16, 17, 18, 19, 21, 22.7, 22.13 (commentaire `source:`), 24, 25, 26.1, 29, 30, 31, 32, 33.1, 34, 36 et 38. Mention facultative : 26.3 et 26.4 (« `genui_a2a` arrêté depuis »). À justifier : 26.9 (`invoke_agent genui`). Chiffres laissés à T45 : 27, 35, 35.1 et 37. Les autres slides E ou P sont seulement à relire contre leurs `.refs` revues le 12-04 ou le 12-05 : c'est la condition de la règle D.

**Occurrences des trois motifs par fichier.** « Lignes » compte les lignes trouvées par `grep -nE "$A|$B|$C"` ; les colonnes A, B et C comptent les correspondances par motif (`grep -oE … | wc -l`).

| Fichier | Lignes | A | B | C | Rattachement aux slides |
|---|---|---|---|---|---|
| 01-intro.html | 2 | 0 | 3 | 0 | 3 : 1 · 4 : 1 → 2/2 |
| 02-genui.html | 50 | 22 | 29 | 17 | 6 : 2 · 8 : 9 · 9 : 13 · 10 : 8 · 12 : 1 · 13 : 3 · 14 : 3 · 14.1 : 3 · 16 : 1 · 17 : 2 · 18 : 5 → 50/50 |
| 03-realtime-voice.html | 5 | 0 | 6 | 0 | 19 : 1 · 21 : 3 · 22.7 : 1 → 5/5 |
| 04-a2a-multi-agent.html | 13 | 7 | 5 | 3 | 24 : 2 · 25 : 1 · 26.1 : 2 · 26.3 : 1 · 26.4 : 6 · 26.9 : 1 → 13/13 |
| 05-project.html | 20 | 1 | 27 | 9 | 29 : 1 · 30 : 5 · 31 : 2 · 32 : 1 · 33.1 : 1 · 36 : 1 · 38 : 9 (dont le commentaire l. 616, placé avant la `<section>`) → 20/20 |
| **Total** | **90** | **30** | **70** | **29** | **90/90 rattachées, aucune orpheline** |

**Hors motifs, mais à changer (relevé manuel) :**
- « GenUI » en majuscules pour désigner le rendu : 3 (l. 82), 29 (l. 106), 31 (l. 262).
- `gemini-3.8-live` : slide 21 (l. 75 et 88).
- `{"path"}` sous le fil v1.0 : slide 12 (l. 283 et 290).
- « `theme` de l'agent ignoré » : slide 34 (l. 421).
- « PR #9 » : slide 38 (l. 647 et 674). « Ce soir » : slide 3 (l. 91).
- AG-UI « pré-1.0 », déjà compté par le motif B en 17 et 24, est faux sur le fond : AG-UI 1.0 est sorti le 2026-09-17.

## Questions pour le porteur
<!-- Q-xx créées : ce qui est bloqué, ce qui continue. -->

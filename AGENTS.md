# AGENTS.md — ai_voice_ui

Application Flutter multi-agents. Elle réunit :
- un **orchestrateur** ;
- un **agent vocal** voice-to-voice temps réel (OpenAI GPT-Live en WebRTC, modèle injecté par `VOICE_MODEL`, `gpt-live-1.1` par défaut ; ou Gemini Live via Firebase AI Logic) ;
- un **agent GenUI** : les écrans sont décrits en A2UI v1.0 et rendus par les paquets `a2ui_core` et `a2ui_flutter` (le package `genui`, arrêté, n'est plus utilisé) ;
- des **outils**, exposés via MCP et A2A.

Le produit en cours de construction est **Genesis Canvas** (cas d'usage « Release Copilot ») : une démo de conférence Flutter desktop. Sa documentation fonctionnelle et technique est dans `product/` (voir § 1 bis).

## 1. Règle n°1 : consulter la base de connaissances AVANT d'agir

La base `knowledge/` est un zettelkasten : des notes markdown atomiques avec frontmatter YAML, plus des index YAML. Elle contient des faits **vérifiés et datés** (fin 2026) sur des API qui changent vite : modèles Live, paquets `a2ui_*` en 0.x, A2UI passé en v1.0. Ta mémoire d'entraînement est probablement obsolète sur ces sujets.

**Procédure obligatoire au début de chaque tâche, avant d'écrire du code ou un plan :**

1. Lire `knowledge/index.yaml` :
   - `tasks` associe un type de tâche aux ids des notes utiles ;
   - `entrypoints` liste les notes fondatrices ;
   - `keywords` sert au routage par domaine.
2. Ouvrir le `index.yaml` du domaine concerné, puis les notes listées. Suivre les `links` sur un niveau au plus.
3. Si l'index ne suffit pas, chercher par mot-clé : `grep -ril "<terme>" knowledge/ --include=*.md`, ou par tag dans `knowledge/tags.yaml`.
4. Citer les ids des notes utilisées dans le plan ou la réponse (par exemple `[rt-gpt-live-lifecycle]`).
5. Une note avec `status: opinion` est une recommandation interne. Elle n'a pas la valeur d'une doc officielle.
6. Si une note contredit la doc officielle actuelle, la doc gagne. **Corriger alors la note** (voir § 5).

Sous Claude Code, le skill `kb-lookup` automatise cette procédure.

## 1 bis. Règle n°1 bis : consulter la documentation produit (`product/`) AVANT d'agir

`product/` décrit tout ce qui est **propre à Genesis Canvas** : fonctionnel (exigences `FR-xx`/`NFR-xx`, règles `RG-xx`, écran, catalogue, scénarios Gherkin), roadmap (jalons, backlog, spikes, questions ouvertes `Q-xx`), architecture du produit et décisions produit (`pdr-*`). Porte d'entrée humaine : `product/README.md`.

**Hiérarchie des sources (pdr-0017) :** la fiche produit fait foi ; les maquettes illustrent la vision du porteur et ne sont jamais suivies à la lettre, ni pour un point technique.

**Frontière :**

| `knowledge/` | `product/` |
|---|---|
| Savoir **réutilisable** sur d'autres projets : faits vérifiés, patterns, décisions technologiques génériques (`adr-*`) | Ce qui est **spécifique** à Genesis Canvas ; cite les notes `knowledge/` par id au lieu de recopier les faits |

**Procédure obligatoire avant toute tâche fonctionnelle, d'architecture produit ou de planification** (en plus du § 1) :

1. Lire `product/index.yaml` : `tasks` associe une tâche type aux ids produit **et** aux ids `knowledge/` utiles ; `zones` route par mots-clés ; `requirement_index` dit où est défini un `FR-xx`, `RG-xx`, `Q-xx`….
2. Ouvrir le `index.yaml` de la zone (`functional/`, `architecture/`, `roadmap/`, `decisions/`), puis les documents listés. Suivre les `links` sur un niveau au plus.
3. Si l'index ne suffit pas : `grep -rn "<terme>" product/ --include=*.md --include=*.feature`.
4. Avant d'agir, vérifier dans `product/decisions/index.yaml` et `product/roadmap/open-questions.md` si le sujet est décidé ou encore ouvert. **Ne jamais trancher une question ouverte ni un écart entre sources** sans décision du porteur.
5. Citer les ids utilisés (`[p-fn-screen]`, `FR-13`, `pdr-0006-replay-fallback-must`, `Q-03`).

**Où écrire :**
- décision **propre au produit** (fonctionnelle ou technique) → `product/decisions/pdr-NNNN-<slug>.md` (gabarit `_template.md`, `next_id` de `decisions/index.yaml`) ;
- décision **réutilisable** sur d'autres projets → `knowledge/decisions/adr-NNNN-<slug>.md` (§ 4) ;
- question non tranchée, écart entre sources, hypothèse non confirmée → `product/roadmap/open-questions.md` (`Q-xx` suivante) ;
- tout autre contenu produit → la zone concernée, en respectant `product/_conventions.md` ; mettre à jour l'`index.yaml` de la zone (et `tasks` de `product/index.yaml` si une nouvelle tâche type apparaît).

**Contrôle :** `python3 -I product/_tools/product_lint.py` doit sortir sans erreur.

Sous Claude Code, les skills `product-lookup` (lire), `product-curate` (écrire) et `product-decide` (décider) automatisent ces procédures ; l'agent `product-steward` les applique pour les mises à jour transverses.

## 2. Règles du projet (non négociables)

- **Architecture :** Clean Architecture combinée à Feature Sliced Design (voir les notes `arch-*`). Les imports ne descendent que vers les couches inférieures. Chaque slice expose une API publique (barrel).
- **DI :** `get_it` + `injectable`, avec injection **par constructeur**. Interdit d'appeler `getIt` dans un widget ou un Bloc, sauf la page racine de composition (pdr-0057).
- **État :** `flutter_bloc` en **Bloc uniquement, Cubit interdit**. Events et states sont des `sealed`/`freezed`. Les flux passent par `emit.forEach`/`onEach`. Choisir un transformer de concurrence explicite.
- **Tests :** TDD (rouge → vert → refactor). Les comportements utilisateur sont décrits en BDD avec `bdd_widget_test` (fichiers `.feature`) **avant** l'implémentation. On ne mocke qu'aux frontières (runners voix, réseau, plateforme).
- **Orchestrateur :** il tourne **côté backend dès le départ** (décision du 2026-10-27). L'app Flutter ne porte que l'audio et WebRTC, le rendu A2UI et les outils locaux sans secret. Voir `adr-0002-orchestrator-backend` ; architecture du produit : `product/architecture/overview.md` (patrons génériques : `ma-target-architecture`, `ma-where-to-run-agents`).
- **Backend :** écrit **en Go** (décision du 2026-10-27), en architecture hexagonale. Les fournisseurs (Live, A2UI) sont isolés derrière des ports. Voir `adr-0003-backend-go` ; architecture du produit : `product/architecture/backend.md`.
  - **Pour Genesis Canvas (démo, pdr-0029 et pdr-0041)** : le backend vit **dans ce dépôt**, sous `backend/`, et tourne **en local** via `docker-compose.yaml` (un conteneur pour l'orchestrateur, un par agent A2A). Les services n'écoutent que sur `127.0.0.1`, **sans authentification utilisateur** ; la clé OpenAI reste côté backend, dans un `.env` non versionné. Le plan de production (`product/roadmap/backend-production-plan.md`, saaster kit, JWT par JWKS) ne s'applique pas à la démo.
  - **Si le backend est un jour exposé hors de la machine** : JWT vérifiés par JWKS (jamais `ParseUnverified`) et origines CORS restreintes (patron générique : `ma-backend-stack-recommendation`).
- **Sécurité :** aucune clé API longue durée côté client. Utiliser des sessions ou jetons éphémères créés par un backend.
- **Voix :**
  - une seule source de capture micro ;
  - fermeture propre de la session (`stop`/`close` distinct de `dispose`) ;
  - les résultats d'outils renvoyés au modèle sont les vrais résultats.
- **Configuration :** modèles, voix et régions sont injectés par configuration, jamais codés en dur.
- **Bugs à ne pas reproduire :** relire `knowledge/projects/ai-voice-widget/risks.md` avant de toucher au code voix.

## 3. Projets de référence

- `~/septeo/ai_voice_widget` : runners OpenAI/Gemini et pont voix → GenUI (`knowledge/projects/ai-voice-widget/`).
- `~/septeo/septeo_saaster_kit` : DI par environnement, routing modulaire, fixture BDD (`knowledge/projects/saaster-kit/`).

## 4. Décisions (historique obligatoire, deux registres)

| Registre | Contenu | Outil sous Claude Code |
|---|---|---|
| `knowledge/decisions/adr-NNNN-*.md` | décisions technologiques **réutilisables** (stack, architecture générique) | `kb-curate` |
| `product/decisions/pdr-NNNN-*.md` | décisions **propres à Genesis Canvas**, fonctionnelles ou techniques ; la section `inherited` de `product/decisions/index.yaml` liste les ADR qui s'appliquent au produit | `product-decide` |

- **Lire les deux registres avant de proposer ou de contester un choix.** On y trouve les décisions déjà prises, leurs raisons, les options écartées et les cas où il faut les réexaminer.
- **Toute nouvelle décision** donne lieu à un nouvel ADR ou PDR. Une décision **remplacée** en donne aussi un nouveau, et l'ancien est marqué « remplacée par ». Une décision réévaluée puis **reconfirmée** s'ajoute à l'historique de son ADR ou PDR existant. Les sorties brutes des panels vont dans `knowledge/decisions/_archive/` pour un ADR, dans `product/decisions/_archive/` pour une PDR. Une décision n'est jamais effacée : on la marque remplacée.
- **Une question tranchée** de `product/roadmap/open-questions.md` passe à « tranchée → pdr-NNNN » ; la PDR cite la `Q-xx`.
- **Signaler explicitement toute hypothèse non confirmée** par le porteur du projet (compétences de l'équipe, contraintes d'hébergement…), et la faire confirmer avant de la noter comme décision. Dans `product/`, elle est marquée « ⚠️ Hypothèse non confirmée » et renvoie à une `Q-xx`.
- **L'assistant recommande, le porteur décide** les vrais arbitrages. L'ADR ou la PDR indique qui a décidé (`decided_by` pour les PDR).
- **Exception : décision contrainte.** Quand une seule réponse découle des faits vérifiés et des décisions déjà prises, l'assistant la tranche, l'enregistre (PDR avec `constraint_basis`) et la signale ; le porteur peut la contester. Parole du porteur (2026-10-29) : « Tu as toutes les infos […], tu pouvais donc prendre la bonne décision seul, non ? »
- **Règle permanente (pdr-0062, 2026-10-30) :** écart fiche/maquette → la fiche s'applique ; fiche muette sur un détail d'interface → l'assistant ou la boucle tranche (PDR acceptée, `decided_by` « Assistant (délégation du porteur, pdr-0062) ») et le signale dans son compte rendu et `specs/progress.md` ; les vrais choix de produit (périmètre, mise en scène des actes, budget, fournisseurs) restent au porteur.

## 5. Entretenir la base `knowledge/`

- **Format :** respecter `knowledge/_conventions.md` (une idée par note, moins de 60 lignes, frontmatter `id`/`tags`/`status`/`updated`/`sources`/`links`).
- **Quand écrire une note :**
  - un fait nouveau et vérifié a été appris (API, piège, décision d'architecture) ;
  - une note est obsolète : la corriger et mettre à jour `updated`.
- **Après chaque ajout :** mettre à jour le `index.yaml` du domaine. Si une nouvelle tâche type apparaît, mettre aussi à jour la section `tasks` de `knowledge/index.yaml`. Mettre à jour `knowledge/tags.yaml`.
- **Contrôle :** lancer `python3 -I knowledge/_tools/kb_lint.py`, qui doit sortir sans erreur.
- **Refactoring périodique :** environ tous les 10 ajouts, fusionner les doublons, scinder les notes trop longues et revoir `entrypoints`/`tasks`. Sous Claude Code : skill `kb-curate`.
- **Documentation produit :** même discipline pour `product/` (voir § 1 bis et `product/_conventions.md`) ; contrôle par `python3 -I product/_tools/product_lint.py`.

## 6. Développement : spécifications et boucle autonome

- **Une fonctionnalité = un dossier `specs/NNN-<slug>/`** (`spec.md`, `plan.md`, `tasks.md`, `status.md`), selon le gabarit SDD léger retenu par le porteur (pdr-0043). Il renvoie aux exigences de `product/` au lieu de les recopier. Avancement global : `specs/progress.md`.
- **Tests d'acceptation** : Flutter dans `test/acceptance/` (bdd_widget_test), Go avec le build tag `acceptance`. Porte de qualité unique : `tools/loop/gate.sh --unit <pile>` pendant une tâche TDD, `tools/loop/gate.sh --full` avant toute fusion ou publication.
- **Boucle autonome** : décrite dans `tools/loop/README.md` et `.claude/skills/dev-loop/SKILL.md`. Elle tourne dans un worktree séparé (`../ai_voice_ui-loop`, branche `loop`) et ne publie sur `main` que par `tools/loop/publish.sh`. Un agent qui n'est pas la boucle ne modifie pas ce worktree.


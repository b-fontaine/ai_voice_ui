# Genesis Canvas

Démo de conférence Flutter desktop : la **voix** du speaker déclenche un **orchestrateur** et des **agents A2A**, qui renvoient de l'**UI déclarative A2UI** (v1.0) rendue en direct par l'app Flutter, avec les paquets `a2ui_core` et `a2ui_flutter`. Cas d'usage : **Release Copilot**, la préparation de la décision go/no-go d'une release mobile, sur des données fictives.

> « L'agent ne génère pas du code, il génère de la donnée d'interface ; le développeur Flutter garde la main sur le rendu via son catalogue. »

## Statut

- Livrable : **démo de talk**, pas un produit de production ([pdr-0001](product/decisions/pdr-0001-conference-demo-deliverable.md)).
- Talk joué le 2026-11-12 (Meetup Flutter Nantes). Depuis, les fonctionnalités 020 à 025 mettent à jour le socle, le moteur de rendu, la voix et le protocole ([pdr-0092](product/decisions/pdr-0092-post-talk-update-scope-and-order.md)) ; avancement dans [`specs/progress.md`](specs/progress.md).
- Pile actuelle (2026-12-05) :
  - Flutter 3.50.1 / Dart 3.14.0 ([pdr-0093](product/decisions/pdr-0093-flutter-3-50-1-pinned.md)), `material_ui` 1.12.0 ([pdr-0095](product/decisions/pdr-0095-material-ui-migration-flutter-3-50.md)) ;
  - rendu A2UI par `a2ui_core` 0.10.0 et `a2ui_flutter` 0.6.0 ([pdr-0096](product/decisions/pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md)) ; fil A2UI v1.0, catalogue `genesis` v2 ([pdr-0098](product/decisions/pdr-0098-a2ui-v1-0-wire-genesis-v2.md)) ;
  - backend Go 1.27.4, `a2a-go` 2.9.0 ([pdr-0094](product/decisions/pdr-0094-go-1-27-4-and-tool-versions-pinned.md)) ;
  - voix : `gpt-live-1.1` par défaut via `openai-go` v4.2.0 ([pdr-0097](product/decisions/pdr-0097-voice-model-gpt-live-1-1-default.md)) ; ce défaut a été essayé en réel le 2026-12-06 avec un client de test en Go (session, délégation, surfaces, voix) ; l'app Flutter, l'arrêt et la coupure de parole restent à essayer en répétition ([Q-99](product/roadmap/open-questions.md) pour les réglages).
- Plusieurs points restent ouverts, dont des écarts entre la fiche produit et les maquettes : voir le [registre des questions ouvertes](product/roadmap/open-questions.md).

## Carte du dépôt

| Dossier | Contenu |
|---|---|
| [`product/`](product/README.md) | Documentation **propre à Genesis Canvas** : fonctionnel (exigences, écran, catalogue, scénarios Gherkin), architecture du produit, roadmap, questions ouvertes, décisions produit (`pdr-*`), sources (fiche produit et maquettes en PDF) |
| [`knowledge/`](knowledge/index.yaml) | Base de connaissances **réutilisable** (zettelkasten) : faits vérifiés et datés sur la voix temps réel, GenUI/A2UI, l'architecture Flutter, Bloc, les tests, les protocoles d'agents, le design system, et décisions technologiques génériques (`adr-*`) |
| `apps/` | `genesis_canvas` : l'app Flutter desktop de la démo ; [`genesis_widgetbook`](apps/genesis_widgetbook/README.md) : catalogue Widgetbook du design system et des composants |
| `packages/` | Slices Flutter (Feature Sliced Design) : `entities/`, `features/`, `shared/` (dont le design system) |
| `backend/` | Orchestrateur et agents A2A en Go (architecture hexagonale), lancés en local par [`docker-compose.yaml`](docker-compose.yaml) |
| `contracts/a2ui/genesis/` | Contrat exécutable du catalogue `genesis` : [`v2`](contracts/a2ui/genesis/v2/README.md) (A2UI v1.0, en vigueur) ; [`v1`](contracts/a2ui/genesis/v1/README.md) (A2UI v0.9, conservé pour le rejeu des journaux v0.9) |
| `testing/` | Doublures et fixtures de test partagées (messages A2UI, faux backend, faux runners voix) |
| [`specs/`](specs/README.md) | Une fonctionnalité = un dossier (spec, plan, tâches, état) ; avancement dans [`specs/progress.md`](specs/progress.md) |
| [`tools/loop/`](tools/loop/README.md) | Boucle de développement autonome : porte de qualité, quota, superviseur, publication |
| `tools/demo/` | Lancement local de la démo (`task demo`) |
| [`slides/`](slides/README.md) | Présentation du talk (reveal.js + Vite) |
| [`docs/`](docs/index.html) | Guide de la démo et trois schémas animés ([`docs/flux/`](docs/flux/index.html) : flux GenUI, flux vocal, acte 1 de bout en bout), avec extraits de code et fichiers concernés ; pages HTML autonomes, à ouvrir dans un navigateur |
| [`spikes/`](spikes/) | Expériences techniques jetables (ex. [`spikes/widgetbook4`](spikes/widgetbook4/README.md)) |
| `.claude/` | Skills et agents utilisés par Claude Code pour consulter et entretenir `knowledge/` et `product/` |
| [`AGENTS.md`](AGENTS.md), [`CLAUDE.md`](CLAUDE.md) | Règles du projet pour les agents IA |

## Lancer

Raccourcis [go-task](https://taskfile.dev) (`task --list`) :

```bash
task demo         # backend et agents en Docker, puis l'app Linux ; requiert .env (OPENAI_API_KEY, voir .env.template)
task demo:clean   # arrête la pile Docker de la démo
task widgetbook   # catalogue Widgetbook dans Chrome
task slides       # présentation
```

## Par où commencer la lecture

1. [`product/README.md`](product/README.md) : le produit en 5 lignes, un parcours de lecture par profil (porteur, dev Flutter, dev backend, agent IA) et la carte des documents.
2. [Vision](product/functional/vision.md), [écran](product/functional/screen.md) et [exigences](product/functional/requirements.md) : ce que la démo doit faire.
3. [Vue d'ensemble de l'architecture](product/architecture/overview.md) et [roadmap](product/roadmap/roadmap.md) : comment elle est construite, et dans quel ordre.
4. [`knowledge/index.yaml`](knowledge/index.yaml) : les faits techniques sur lesquels tout repose.

## Conventions de travail

- **Architecture** : Clean Architecture + Feature Sliced Design ; DI `get_it` + `injectable` par constructeur ; `flutter_bloc` en Bloc uniquement. Orchestrateur côté backend, écrit en Go (architecture hexagonale). Détail : [`AGENTS.md`](AGENTS.md) § 2.
- **Tests** : TDD (rouge → vert → refactor). Les comportements sont décrits en BDD (`bdd_widget_test`, fichiers `.feature`) **avant** l'implémentation ; les scénarios de référence sont dans [`product/functional/features/`](product/functional/features/).
- **Décisions** : deux registres. Les ADR génériques vont dans [`knowledge/decisions/`](knowledge/decisions/index.yaml) et les décisions produit dans [`product/decisions/`](product/decisions/index.yaml). Une décision n'est jamais effacée, on la marque remplacée. L'assistant recommande, le porteur décide.
- **Contrôle de la documentation** : les deux commandes suivantes doivent sortir sans erreur.

```bash
python3 -I knowledge/_tools/kb_lint.py
python3 -I product/_tools/product_lint.py
```

## Comment les agents IA utilisent ce dépôt

- [`AGENTS.md`](AGENTS.md) est la consigne commune à tous les agents. Avant d'agir, ils consultent `knowledge/` (§ 1) et `product/` (§ 1 bis) à partir de leurs `index.yaml`, et respectent les règles non négociables (§ 2).
- Sous Claude Code ([`CLAUDE.md`](CLAUDE.md)), les skills automatisent ces procédures :

| Skill ou agent | Rôle |
|---|---|
| `kb-lookup` / `kb-curate` | lire / entretenir `knowledge/` |
| `product-lookup` / `product-curate` | lire / entretenir `product/` |
| `product-decide` | enregistrer une décision produit (`pdr-*`) |
| `product-steward` (agent) | mises à jour transverses de `product/` |

## Licence

Voir [`LICENSE`](LICENSE).

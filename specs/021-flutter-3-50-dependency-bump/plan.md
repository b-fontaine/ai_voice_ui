# 021 — Plan technique

> Montée de socle sans changement de comportement. La suite existante (unitaires, 137 scénarios d'acceptation Flutter, acceptation Go) est le test de chaque tâche, **lancée à chaque montée** (revue du plan P4). Seuls tests nouveaux : des tests de caractérisation de l'adaptateur A2A, verts sous v2.7.0 avant la montée (P6).
>
> **Amendé par la revue du plan (2026-12-04, À AMENDER, P1 à P8)** ; le détail des tâches fait foi : `tasks.md`.

## Où
| Pile | Paquet / module | Couche ou slice | Fichiers créés ou modifiés |
|---|---|---|---|
| Flutter | tout le workspace (`pubspec.yaml` racine, `apps/*`, `packages/*`, `testing/*`) | `environment:` | 19 `pubspec.yaml` (sdk 3.14.0, flutter 3.50.1), `pubspec.lock` |
| Flutter | `packages/features/*` (7 slices), `testing/bloc_harness`, `apps/genesis_canvas` | dépendances | `bloc` 9.2.2, `flutter_bloc` 9.1.2, `bloc_concurrency` 0.3.1 |
| Flutter | `packages/features/voice_session`, `apps/genesis_canvas` | dépendances (adaptateur voix) | `flutter_webrtc` 1.7.0 ; code de l'adaptateur WebRTC seulement si l'API a changé |
| Flutter | `apps/genesis_canvas` | tests d'acceptation | `bdd_widget_test` 3.0.5 (3.1.0 et `build_runner` 2.17.x exigent `build` 5, bloqué par `injectable_generator` 3.1.3 et `widgetbook`) ; `build_runner` reste 2.16.1 ; tests générés identiques |
| Flutter | `packages/entities/{catalog,session}` | dev | `test` 1.32.0 (1.31.1 ne se résout pas avec `test_api` 0.7.14 du SDK ; 1.33.0 exige 0.7.15) |
| Flutter | `genesis_canvas`, `feature_canvas`, `shared_design_system`, `genesis_widgetbook`, `real_fonts` | imports Material | `material_ui` exact ; 116 `deprecated_member_use` (dépréciation formelle de `package:flutter/material.dart` en 3.50) corrigés par `dart fix` ; `appBuilder` Widgetbook ; `apps/genesis_canvas/build.yaml` (commentaire) |
| Flutter | `apps/genesis_canvas/linux/` | natif | fichiers régénérés par `flutter build linux` (gabarits CMake 3.50, plugins) |
| Flutter | `apps/genesis_widgetbook` | catalogue | `widgetbook` 4.0.0-beta.15 (se résout), sinon beta.14 conservée |
| Flutter | `testing/bloc_harness` | commentaire | cause périmée « test_api 0.7.12 » (l. 11 à 13) |
| Flutter | partout où l'analyseur le signale | — | corrections de dépréciations nouvelles (sans `// ignore`) |
| Go | `backend/orchestrator`, `backend/agents` | `go.mod`, `go.sum` | `go 1.27.4` ; `a2a-go/v2` v2.9.0 ; `golang.org/x/*` en dernière version (`@latest` explicite, identique dans les deux modules) |
| Go | `backend/orchestrator/internal/adapter/a2aclient` | adaptateur | `agent_test.go` (caractérisation : non-200, 401/403, événement inconnu) ; `agent.go` `classify` seulement si le type d'erreur change |
| Go | `backend/orchestrator/Dockerfile`, `backend/agents/Dockerfile` | image de build | `golang:1.27.4@sha256:<digest relevé par docker pull>` |
| Go | adaptateurs A2A (`backend/*/internal/...`) | adaptateur | seulement si les changements de comportement d'a2a-go 2.9.0 l'exigent (tests d'acceptation Go comme filet) |

Non touchés : `genui` 0.10.4 et `a2ui_core` (022), `openai-go` v3 (023), `spikes/`, `slides/` (025), `docker-compose.yaml`, `.github/workflows/ci.yaml` et `Taskfile.yml` (lisent déjà les versions dans `pubspec.yaml` et `go.mod`).

## Contrats
- **Aucun contrat ne change** : fil A2UI v0.9, A2A (agents ↔ orchestrateur), app-channel, events et states des Blocs, configuration injectée.
- A2A : a2a-go 2.9.0 annonce des « Behavior Changes » (historique tronqué, `contextId` par défaut, erreurs typées). Le contrat observable entre orchestrateur et agents (tests d'acceptation Go, build tag `acceptance`) doit rester identique ; si un comportement par défaut change, l'adaptateur rétablit explicitement l'ancien comportement plutôt que d'adapter les tests. **Exception nommée (revue du code R1)** : a2a-go 2.9.0 #532, un événement de flux de type inconnu est ignoré par le client au lieu de faire échouer la tâche ; non rétablissable proprement (aucune option stricte, paquet interne) ; accepté par décision contrainte (pdr-0092 vise 2.9.0, nos agents n'émettent jamais de type inconnu), figé par `TestSendUnknownStreamEventIsSkipped`, consigné dans la PDR Go (T92) ; réexaminer si un agent tiers entre dans la démo.
- Versions : épinglage exact maintenu (pdr-0010), sans `^` ; `pubspec.lock` et `go.sum` committés.

## Ordre et méthode
1. **T05 — lecture des sources et matrice de résolution** (session principale) : changements cassants Flutter 3.50 / Dart 3.14, notes Go 1.27.4, changelogs `flutter_webrtc` 1.7.0, `bdd_widget_test`, `widgetbook` beta.15, `a2a-go` 2.8.0 et 2.9.0 ; `flutter pub get --dry-run` de chaque montée. Faits notés dans `research.md` de 021 ; consignés dans `knowledge/` à la clôture (kb-curate), 020 complétera.
2. Flutter, une montée par tâche : SDK et `test` 1.32.0, sans `pub upgrade` (T10) → migration `material_ui` (T10b, même étape verte) → bloc (T11) → `flutter_webrtc` (T12) → `build_runner` constaté plafonné (T13) → `bdd_widget_test` 3.0.5 (T14) → `widgetbook` (T15) → évaluation de `bloc_test` (T16, sans adoption) → transitives (T17).
3. Go, en parallèle de la pile Flutter (seules les deux piles sont parallèles ; dans chaque pile une tâche à la fois) : toolchain 1.27.4 avec les Dockerfiles (T20) → `a2a-go` 2.9.0, tests de caractérisation d'abord (T21) → `golang.org/x/*` (T22) → images et compose (T23).
4. **Porte de chaque montée** : `gate.sh --unit <pile>` puis l'acceptation de la pile (Flutter : 137 réussites ; Go : `-tags acceptance` dans les deux modules). Un commit par tâche.
5. **Annulation** (dans le cadre de `dev-loop`, qui passe l'étape en Bloquée à 3/3) : (a) version non résolvable d'après T05 = pas de tentative ; (b) montée en échec annulée dès le diagnostic (au plus 2 tentatives), par `git restore --source=HEAD` de ses manifestes et verrous, porte de nouveau verte, « conservée en X, cause, réexaminer si » noté, tâche « faite (annulée) » ; (c) T10, T10b et `genui` 0.10.4 sous 3.50.1 ne s'annulent pas : Bloquée et `Q-xx`.

## Références
- `product/architecture/stack.md` (versions), `product/architecture/quality.md` (porte, CI)
- Décisions : pdr-0092 (décision 2, ordre), pdr-0010 (épinglage), pdr-0090 (Flutter, à remplacer), pdr-0047 (Go, à remplacer), pdr-0031 (CI), adr-0008 (Widgetbook bêta épinglée)
- Notes `knowledge/` : [ma-package-versions], [bloc-packages-versions], [di-setup-versions], [test-bloc-test], [ds-widgetbook-versions], [proto-rtc-flutter-packages], [proto-a2a-go-v03-compat], [test-bdd-widget-test]
- Relevé : `specs/020-post-talk-knowledge-refresh/research.md` § 5 à 7

## Risques
- **Point de départ rouge** : sous le SDK local 3.50.1, `flutter pub get` échoue tant que T10 n'est pas faite ; ce rouge est la référence (T01), pas une régression. La référence « avant » côté rendu : captures act1 à act3 de 019 (`.omc/state/loop/snapshots/20261103-1625*`, `…162747-act3-replay.png`), antérieures à `f67d90e` (bordure en tirets de la Barre d'actions : écart attendu), et la CI verte de `main` sur `a23d4f7`.
- **Dépréciation formelle de `package:flutter/material.dart` en 3.50** : 116 `deprecated_member_use`, bloquants sous `--fatal-infos` → T10b migre vers `material_ui`. Risque de comportement : `genui` 0.10.4 importe `flutter/material` (27 fichiers, `Theme.of` 18 fois) ; `material_ui` est une copie, ses `Material`/`ThemeData` sont d'autres types, un widget `genui` peut ne plus trouver ses ancêtres → acceptation et capture à T10b ; échec non réparable → `Q-xx` pour le porteur (reporter après 022 ou exception d'analyse temporaire), pas de choix de la boucle.
- **`flutter_webrtc` 1.7.0 et la voix** ([proj-avw-risks]) : libwebrtc native remplacée sous Linux (m150), `webrtc_interface` 1.6.0 ; un seul fichier l'importe (`flutter_web_rtc_platform.dart`) et aucun test ne l'exécute → changelog relu contre `stop`/`close`/`dispose`, `flutter build linux` et `app-smoke` (plugin chargé) ; **l'essai réel au micro n'est possible qu'en 023** (pdr-0092 décision 4) : ⚠️ noté dans `status.md` et la PDR. Option pour le porteur, non tranchée : déplacer cette montée en 023.
- **Natif Linux hors CI** : la CI ne construit pas l'app Linux → `flutter build linux --debug` à T10 et T12, fichiers régénérés committés.
- **Résolution** (essais de la revue du plan) : `build_runner` 2.17.x et `bdd_widget_test` 3.1.0 bloqués par `build` 5 → non tentés ; l'ensemble {bloc 9.2.2, flutter_bloc 9.1.2, bloc_concurrency 0.3.1, flutter_webrtc 1.7.0, bdd_widget_test 3.0.5, widgetbook beta.15, build_runner 2.16.1} se résout ; à reconfirmer par la matrice T05.
- **`tools/flutter-upgrade.sh` lance `flutter pub upgrade`** (22 transitives, dont `webrtc_interface`, `dart_webrtc`, `analyzer`) → le lock est restauré puis `pub get` (T10) ; les transitives montent à part en T17.
- **Régénération `bdd_widget_test` 3.0.5** (`literalParameters` désactivée par défaut) : tests générés identiques attendus → nombre de scénarios (137) et liste des `.feature` comparés avant et après.
- **a2a-go 2.8.0 et 2.9.0** : 2.8.0 change le client (erreurs JSON-RPC sur non-200 #559, `A2A-Version` en Major.Minor #555, `CancelTask` #521/#522, événements de statut en cache #508) ; `classify`, `handle` et `cancelRemote` de `a2aclient/agent.go` en dépendent → tests de caractérisation verts sous v2.7.0 avant la montée ; correction dans l'adaptateur (`errors.As(*a2a.Error)`), jamais en affaiblissant un test. Historique tronqué et `contextId` par défaut (2.9.0) : sans effet ici.
- **Digest de l'image `golang:1.27.4`** : digest d'index multi-architecture relevé par `docker buildx imagetools inspect`, jamais inventé ; `go.mod` et Dockerfiles dans le même commit (sinon `GOTOOLCHAIN=auto` télécharge une toolchain au build).
- **Dépréciations nouvelles** : `flutter analyze --fatal-infos` (CI) les rend bloquantes → corrigées dans la tâche qui les fait apparaître.

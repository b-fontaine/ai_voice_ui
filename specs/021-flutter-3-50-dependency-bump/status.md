# 021 — État

- **Étape** : TDD (prochaines : T10 Flutter et T20 Go, en parallèle)
- **Tentatives** : 1/3
- **Tâche en cours** : T10, T10b (Flutter) ; T22 (Go)
- **Fichiers touchés** (tâche en cours) : —
- **Branche** : feat/021-flutter-3-50-dependency-bump
- **Backlog** : après le talk (pdr-0092)
- **Dépend de** : — (première fonctionnalité ; ordre corrigé le 2026-12-04)
- **Mis à jour** : 2026-12-04

## Journal
| Date | Étape | Fait | Preuve (journal gate.sh, capture) |
|---|---|---|---|
| 2026-12-04 | — | `spec.md` rédigée hors boucle par l'assistant à la demande du porteur, à partir du relevé `specs/020-post-talk-knowledge-refresh/research.md` | — |
| 2026-12-04 | Définir | `plan.md` et `tasks.md` écrits (T01 référence rouge ; T05 lecture des sources ; T10 à T16 Flutter, une montée par tâche ; T20 à T23 Go en parallèle ; T90 à T94 clôture). Aucun choix nouveau : versions et ordre fixés par pdr-0092 et la spec. Branche `feat/021-flutter-3-50-dependency-bump` créée depuis `loop` (= `origin/main` `a23d4f7`). Vérification différée : essai au micro sous Flutter 3.50.1 et `flutter_webrtc` 1.7.0 → 023 | `plan.md`, `tasks.md` |
| 2026-12-04 | Revue du plan | architect-reviewer (Opus), mode PLAN : **À AMENDER** (3 bloquantes, 4 importantes, 1 mineure regroupée) ; P1 à P8 intégrées à `plan.md`, `tasks.md` et à l'encadré de `spec.md` § Versions visées | essais de la revue sur une copie de l'arbre (SDK 3.50.1) |
| 2026-12-04 | Gherkin (T01) | Référence de départ. **Flutter rouge pour la bonne raison** : `The current Dart SDK version is 3.14.0. Because genesis_canvas_workspace requires SDK version 3.13.7, version solving failed.` (58 contrôles, `pub get` en échec dans chaque paquet). Référence Flutter « avant » : CI `ci` verte sur `main` `a23d4f7` (2026-12-04T18:08:49Z). Acceptation Flutter : 16 `.feature`, **137 `testWidgets`** générés (committés). Go (toolchain locale 1.27.4) : `gate --unit go` vert, 10 contrôles ; `go test -race -tags acceptance` : orchestrator 1359 tests (sous-tests compris) verts, agents 547 verts, 0 échec | `.omc/state/loop/gates/20261204-192706-unit-flutter.log` (rouge attendu), `.omc/state/loop/gates/20261204-192727-unit-go.log` |
| 2026-12-04 | TDD (T05) | Sources lues et matrice de résolution : [`research.md`](research.md). La matrice confirme la revue du plan : `bdd_widget_test` 3.1.0 et `build_runner` 2.17.1 ❌ (`build` 5) ; ensemble retenu ✅ ; `material_ui` 1.12.0 ✅ ; `bloc_test` 10.0.1 se résout (non adopté). Faits nouveaux : le code de `dart fix` est `migrate_design_widgets` ; `material_ui` fournit `MaterialUiCompatibilityBridge` pour les sous-arbres encore en `flutter/material` (`genui`) ; a2a-go 2.9.0 : non-200 sans corps → `*a2a.Error`, événement de flux inconnu ignoré (les deux touchent `a2aclient`) ; `bloc_concurrency` 0.3.1 change `droppable` ; digest `golang:1.27.4` relevé. T10b, T11, T20, T22 précisées | `research.md` § 1 à 4 |
| 2026-12-04 | TDD (T20) | Go 1.27.4 : `go.mod` des deux modules et `Dockerfile` en `golang:1.27.4@sha256:6c84d962…` (index multi-architecture, base `buildpack-deps:trixie-scm` comme 1.27.3), même commit `4b19ddc` ; `go mod tidy` sans diff ; `go vet` propre (avec et sans `acceptance`) ; acceptation Go orchestrator 1359 / agents 547 verts (= T01) ; `docker build` des deux images OK sans téléchargement de toolchain | `.omc/state/loop/gates/20261204-193631-unit-go.log` |
| 2026-12-04 | TDD (T21, tentative 1) | Tests de caractérisation committés (`e4e44c5`), verts sous v2.7.0 : `TestSendHTTPStatusWithoutJSONRPCBody` (500, 401, 403) et `TestSendUnknownStreamEventFailsTask`. Sous v2.9.0 : #595 sans effet observable (`*a2a.Error` tombe sur la même nature par défaut de `classify`, aucune correction d'adaptateur) ; **#532 change un comportement** : un événement de flux de type inconnu est ignoré par le client (`streamRequestToEvents`, `eventjson.ErrUnknownEventType`) et la tâche se termine en succès au lieu d'échouer ; aucune option ne rétablit le mode strict (paquet interne), sauf réanalyser le SSE dans un `RoundTripper` (écarté). Montée annulée pour l'instant (`go.mod`/`go.sum` remis à HEAD). **Décision contrainte de la boucle, contestable** : accepter #532 (pdr-0092 et la spec visent 2.9.0 ; nos agents n'émettent jamais de type inconnu, donc aucun effet sur la démo ; changement voulu en amont pour la compatibilité ascendante ; 2.8.0 n'apporterait rien au produit) ; le test fige le nouveau comportement ; consigné dans la PDR Go de T92 | `.omc/state/loop/gates/20261204-194223-unit-go.log`, `…194601-unit-go.log` |
| 2026-12-04 | TDD (T21, tentative 2) | a2a-go v2.9.0 dans les deux modules (`91144b0`) ; MVS : `x/mod` v0.41.0 (les deux), `x/sync` v0.23.0 (agents) ; `TestSendUnknownStreamEventFailsTask` remplacé par `TestSendUnknownStreamEventIsSkipped` (natures `[Submitted, Completed]`, même TaskID, aucun `CancelTask`, injection comptée) ; `agent.go` inchangé ; acceptation Go orchestrator 1364 (1359 + 5 nouveaux) / agents 547 verts ; `go vet` et `gofmt` propres | `.omc/state/loop/gates/20261204-194937-unit-go.log` |

## Revue d'architecte

### Revue du plan (2026-12-04) — VERDICT PLAN : À AMENDER
Essais de l'architecte sur une copie (`git archive`) avec le SDK 3.50.1, pub.dev, proxy Go et releases GitHub lus le 2026-12-04 : `test` 1.32.0 → `pub get` résolu ; `dart format` sans diff ; `build_runner` régénère `injection.config.dart` et les 16 fichiers d'acceptation à l'identique ; 116 `deprecated_member_use` et aucun autre diagnostic.

- [x] **P1 [bloquant]** `test` 1.31.1 impose `test_api` 0.7.12, `flutter_test` 3.50.1 impose 0.7.14 → `test` 1.32.0 (1.33.0 exige 0.7.15 : relevé de 020 faux) ; `flutter-upgrade.sh` lance `pub upgrade` (22 transitives) → lock restauré puis `pub get` dans T10, transitives en T17.
- [x] **P2 [bloquant]** 116 `deprecated_member_use` (dépréciation formelle de `package:flutter/material.dart`) : genesis_canvas 45, feature_canvas 41, shared_design_system 27, genesis_widgetbook 2, real_fonts 1 → T10b migration `material_ui` (même étape verte que T10) ; risque `genui` 0.10.4 (types Material distincts) ; échec non réparable → `Q-xx`, ne pas trancher ; PDR contrainte en T92.
- [x] **P3 [bloquant]** `build_runner` 2.17.x et `bdd_widget_test` 3.1.0 exigent `build` 5, contre `injectable_generator` 3.1.3 et `widgetbook` (`build ^4`) ; 2.17.0 retirée, 2.16.2 en échec → T05 matrice de résolution ; T13 sans tentative ; T14 en 3.0.5 ; T16 `bloc_test` 10.0.1 à vérifier sans adoption ; T92 `constraint_basis`.
- [x] **P4 [important]** `gate.sh --unit` exclut l'acceptation → porte de chaque montée = unit + acceptation de la pile (137 Flutter ; Go `-tags acceptance`) ; T01 référence CI `a23d4f7` ; T91 act1 à act3, écart attendu `f67d90e`. (Option non retenue sans le porteur : capture de référence fraîche sous un second SDK 3.47.9.)
- [x] **P5 [important]** `flutter_webrtc` 1.7.0 (libwebrtc m150, `webrtc_interface` 1.6.0) non exercé par les tests ; CI sans build Linux → `flutter build linux` + `app-smoke` à T10 et T12, `linux/` régénéré committé ; changelog relu contre `stop`/`close`/`dispose` ; ⚠️ voix réelle → 023. Option pour le porteur, non tranchée : déplacer cette montée en 023.
- [x] **P6 [important]** a2a-go 2.8.0 change aussi le client (#559, #555, #521, #522, #508) ; `classify`/`handle`/`cancelRemote` → tests de caractérisation verts sous v2.7.0 avant T21 ; deux modules dans le même commit.
- [x] **P7 [important]** règle d'annulation réécrite (a à d) dans le cadre de `dev-loop`.
- [x] **P8 [mineur]** [P] retiré entre T20 à T22 ; T22 en `@latest` explicite identique dans les deux modules (la revue proposait de la supprimer ; gardée car la spec vise « dernières ») ; digest d'index par `buildx imagetools inspect`, `go.mod` et Dockerfiles ensemble ; T92 et T93 complétées (fichiers et notes listés).

## Questions pour le porteur
<!-- Q-xx créées : ce qui est bloqué, ce qui continue. -->
- Sans bloquer (revue du plan P5) : la montée `flutter_webrtc` 1.7.0 reste dans 021 comme le prévoit la spec ; le porteur peut préférer la placer en 023, avec l'essai au micro.
- ⚠️ Vérification différée : essai réel au micro sous Flutter 3.50.1 et `flutter_webrtc` 1.7.0 → 023 (pdr-0092, décision 4).

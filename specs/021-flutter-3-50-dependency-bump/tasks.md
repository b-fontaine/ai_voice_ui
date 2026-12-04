# 021 — Tâches

Format : `- [ ] Txx [P?] <pile> — <tâche> · test d'abord : <test qui doit échouer>`. `[P]` = indépendante des autres tâches ouvertes.

Pas de scénario Gherkin nouveau (le comportement ne change pas, spec § Scénarios) : la suite existante est le test de chaque montée. « Test d'abord » désigne ici le rouge constaté avant la montée, ou la suite qui doit rester verte.

## Gherkin (référence de départ)
- [ ] T01 Flutter + Go — établir la référence : `gate.sh --unit flutter` rouge pour la bonne raison (contrainte SDK 3.47.9 contre SDK local 3.50.1, `pub get` en échec) ; `gate.sh --unit go` vert ; nombre de scénarios d'acceptation Flutter (137) et liste des `.feature` relevés · test d'abord : le rouge Flutter est cité dans `status.md`

## TDD
- [ ] T05 Doc (session principale) — lire à la source et noter dans `specs/021-flutter-3-50-dependency-bump/research.md` : changements cassants Flutter 3.50 / Dart 3.14 (dont découplage Material), notes de Go 1.27.4, changelogs `flutter_webrtc` 1.7.0, `bdd_widget_test` 3.1.0, `widgetbook` 4.0.0-beta.15, `a2a-go` 2.9.0 (« Behavior Changes ») · test d'abord : sans objet (documentaire), préalable à T10, T12, T14, T15, T21
- [ ] T10 Flutter — `tools/flutter-upgrade.sh` : 19 `pubspec.yaml` en sdk 3.14.0 / flutter 3.50.1, `pubspec.lock` ; dépendances directes inchangées ; corriger les dépréciations nouvelles signalées par `flutter analyze --fatal-infos` · test d'abord : T01 (rouge) → `gate.sh --unit flutter` vert, `tools/flutter-upgrade.sh --check` vert
- [ ] T11 Flutter — `bloc` 9.2.2, `flutter_bloc` 9.1.2, `bloc_concurrency` 0.3.1 dans tous les paquets qui les déclarent · test d'abord : `gate.sh --unit flutter` vert avant et après
- [ ] T12 Flutter — `flutter_webrtc` 1.7.0 (`voice_session`, `genesis_canvas`) ; adapter l'adaptateur WebRTC seulement si l'API a changé (T05) · test d'abord : tests de `voice_session` et scénarios voix verts avant et après
- [ ] T13 Flutter — `test` à la version imposée par le SDK 3.50.1 (`entities/catalog`, `entities/session`) ; `build_runner` 2.17.1 si la résolution le permet (sinon 2.16.1 conservé et noté) · test d'abord : `gate.sh --unit flutter` vert, génération `build_runner` sans diff inattendu
- [ ] T14 Flutter — `bdd_widget_test` 3.1.0, tests d'acceptation régénérés · test d'abord : 137 scénarios avant ; 137 verts après, même liste de `.feature`, aucun scénario retiré ni affaibli
- [ ] T15 Flutter — `widgetbook` 4.0.0-beta.15 si elle se résout et que les stories (tests du catalogue) passent ; sinon beta.14 conservée et noté · test d'abord : tests de `apps/genesis_widgetbook` verts avant et après
- [ ] T16 Flutter — évaluer si `bloc_test` 10.0.1 se résout sous le SDK 3.50.1 (`flutter pub add --dry-run`), **sans l'adopter** ; résultat noté pour le porteur · test d'abord : sans objet (évaluation)
- [ ] T20 [P] Go — toolchain Go 1.27.4 : `go.mod` de `backend/orchestrator` et `backend/agents` ; `Dockerfile` des deux modules en `golang:1.27.4@sha256:<digest relevé>` · test d'abord : `gate.sh --unit go` vert avant et après ; `go vet` (avec et sans `acceptance`) propre
- [ ] T21 [P] Go — `github.com/a2aproject/a2a-go/v2` v2.9.0 dans les deux modules ; si un comportement par défaut change le contrat observable (historique, `contextId`, erreurs), le rétablir explicitement dans l'adaptateur · test d'abord : tests d'acceptation Go (`-tags acceptance`) verts avant et après
- [ ] T22 [P] Go — `golang.org/x/*` en dernier correctif (`go get -u=patch golang.org/x/...` puis `go mod tidy`), `openai-go` non touché (023) · test d'abord : `gate.sh --unit go` vert
- [ ] T23 Go — `docker compose build` puis démarrage des conteneurs, `backend/check-compose.sh` et son auto-test verts · test d'abord : build et démarrage OK avant et après

## Clôture
- [ ] T90 `tools/loop/gate.sh --full` vert sur arbre propre
- [ ] T91 `tools/loop/app-smoke.sh act1-replay` : capture comparée à `.omc/state/loop/snapshots/20261103-162507-act1-replay.png` (019), sans écart visible
- [ ] T92 Décisions (product-decide) : PDR Flutter 3.50.1 qui remplace pdr-0090 ; PDR Go 1.27.4 / `a2a-go` 2.9.0 qui remplace pdr-0047 (en reprenant ses autres points : Style Dictionary, `genui` 0.10.4 jusqu'à 022) ; `decided_by` porteur, parole du 2026-12-04 citée dans pdr-0092
- [ ] T93 `product/architecture/stack.md` (product-curate) ; notes `knowledge/` de versions (kb-curate) : [ma-package-versions], [bloc-packages-versions], [di-setup-versions], [test-bloc-test], [ds-widgetbook-versions], [proto-rtc-flutter-packages] ; note : essai au micro sous 3.50.1 et `flutter_webrtc` 1.7.0 différé à 023
- [ ] T94 Revue architect-reviewer (CONFORME attendu) + refactorisations ; `gate.sh --full` vert ; fusion et `publish.sh`

# 021 — Plan technique

> Montée de socle sans changement de comportement. La suite existante (unitaires, 137 scénarios d'acceptation Flutter, acceptation Go) est le test de chaque tâche ; aucun test nouveau n'est écrit, sauf pour corriger une dépréciation qui en exige un.

## Où
| Pile | Paquet / module | Couche ou slice | Fichiers créés ou modifiés |
|---|---|---|---|
| Flutter | tout le workspace (`pubspec.yaml` racine, `apps/*`, `packages/*`, `testing/*`) | `environment:` | 19 `pubspec.yaml` (sdk 3.14.0, flutter 3.50.1), `pubspec.lock` |
| Flutter | `packages/features/*` (7 slices), `testing/bloc_harness`, `apps/genesis_canvas` | dépendances | `bloc` 9.2.2, `flutter_bloc` 9.1.2, `bloc_concurrency` 0.3.1 |
| Flutter | `packages/features/voice_session`, `apps/genesis_canvas` | dépendances (adaptateur voix) | `flutter_webrtc` 1.7.0 ; code de l'adaptateur WebRTC seulement si l'API a changé |
| Flutter | `apps/genesis_canvas` | tests d'acceptation | `bdd_widget_test` 3.1.0, `build_runner` 2.17.1 si résolu ; fichiers `*_test.dart` régénérés |
| Flutter | `packages/entities/{catalog,session}` | dev | `test` à la version imposée par le SDK 3.50.1 |
| Flutter | `apps/genesis_widgetbook` | catalogue | `widgetbook` 4.0.0-beta.15 si résolu et stories vertes, sinon beta.14 conservée |
| Flutter | partout où l'analyseur le signale | — | corrections de dépréciations nouvelles (sans `// ignore`) |
| Go | `backend/orchestrator`, `backend/agents` | `go.mod`, `go.sum` | `go 1.27.4` ; `a2a-go/v2` v2.9.0 ; `golang.org/x/*` en dernière version de correctif |
| Go | `backend/orchestrator/Dockerfile`, `backend/agents/Dockerfile` | image de build | `golang:1.27.4@sha256:<digest relevé par docker pull>` |
| Go | adaptateurs A2A (`backend/*/internal/...`) | adaptateur | seulement si les changements de comportement d'a2a-go 2.9.0 l'exigent (tests d'acceptation Go comme filet) |

Non touchés : `genui` 0.10.4 et `a2ui_core` (022), `openai-go` v3 (023), `spikes/`, `slides/` (025), `docker-compose.yaml`, `.github/workflows/ci.yaml` (lit déjà les versions dans `pubspec.yaml` et `go.mod`).

## Contrats
- **Aucun contrat ne change** : fil A2UI v0.9, A2A (agents ↔ orchestrateur), app-channel, events et states des Blocs, configuration injectée.
- A2A : a2a-go 2.9.0 annonce des « Behavior Changes » (historique tronqué, `contextId` par défaut, erreurs typées). Le contrat observable entre orchestrateur et agents (tests d'acceptation Go, build tag `acceptance`) doit rester identique ; si un comportement par défaut change, l'adaptateur rétablit explicitement l'ancien comportement plutôt que d'adapter les tests.
- Versions : épinglage exact maintenu (pdr-0010), sans `^` ; `pubspec.lock` et `go.sum` committés.

## Ordre et méthode
1. **T05 — lecture des sources** (session principale) : changements cassants Flutter 3.50 / Dart 3.14, notes Go 1.27.4, changelogs `flutter_webrtc` 1.7.0, `bdd_widget_test` 3.1.0, `widgetbook` beta.15, `a2a-go` 2.9.0. Faits notés dans `research.md` de 021 ; consignés dans `knowledge/` à la clôture (kb-curate), 020 complétera.
2. Flutter, une montée par tâche : SDK seul (T10) → bloc (T11) → `flutter_webrtc` (T12) → `test`/`build_runner` (T13) → `bdd_widget_test` (T14) → `widgetbook` (T15) → évaluation de `bloc_test` (T16, sans adoption).
3. Go, en parallèle de la pile Flutter (piles disjointes) : toolchain 1.27.4 (T20) → `a2a-go` 2.9.0 (T21) → `golang.org/x/*` (T22) → images et compose (T23).
4. Une montée qui casse et ne se répare pas en trois tentatives est **annulée seule** (retour à la version précédente de ce paquet), consignée dans `status.md`, et la suite continue.

## Références
- `product/architecture/stack.md` (versions), `product/architecture/quality.md` (porte, CI)
- Décisions : pdr-0092 (décision 2, ordre), pdr-0010 (épinglage), pdr-0090 (Flutter, à remplacer), pdr-0047 (Go, à remplacer), pdr-0031 (CI), adr-0008 (Widgetbook bêta épinglée)
- Notes `knowledge/` : [ma-package-versions], [bloc-packages-versions], [di-setup-versions], [test-bloc-test], [ds-widgetbook-versions], [proto-rtc-flutter-packages], [proto-a2a-go-v03-compat], [test-bdd-widget-test]
- Relevé : `specs/020-post-talk-knowledge-refresh/research.md` § 5 à 7

## Risques
- **Point de départ rouge** : sous le SDK local 3.50.1, `flutter pub get` échoue tant que T10 n'est pas faite ; ce rouge est la référence (T01), pas une régression. La référence « avant » côté rendu est la capture `.omc/state/loop/snapshots/20261103-162507-act1-replay.png` (019) et la CI de `main`.
- **Découplage Material de Flutter 3.50** (`material_ui`) → T05 le lit ; si des imports Material doivent changer, ils changent dans T10 ; la suite d'acceptation et la capture T91 couvrent le rendu.
- **`flutter_webrtc` 1.7.0 et la voix** ([proj-avw-risks]) → lecture du changelog avant la montée ; tests de `voice_session` et scénarios voix (faux runners) ; **l'essai réel au micro n'est possible qu'en 023** (pdr-0092 décision 4) : noté dans `status.md` comme vérification différée.
- **Résolution** : `build_runner`, `widgetbook` beta.15, `bloc_test` peuvent ne pas se résoudre sous `test_api` du SDK 3.50.1 → chaque montée est conditionnelle ; échec = version précédente conservée et noté (hypothèse ⚠️ de pdr-0092).
- **Régénération `bdd_widget_test` 3.1.0** : un diff de génération peut changer des noms de tests → le nombre de scénarios (137) et la liste des fichiers `.feature` sont comparés avant et après.
- **a2a-go 2.9.0** : comportements par défaut changés → tests d'acceptation Go ; un échec visible côté contrat est corrigé dans l'adaptateur (configuration explicite), jamais en affaiblissant un test.
- **Digest de l'image `golang:1.27.4`** : relevé par `docker pull` puis `docker inspect` le jour de la montée, jamais inventé.
- **Dépréciations nouvelles** : `flutter analyze --fatal-infos` (CI) les rend bloquantes → corrigées dans la tâche qui les fait apparaître.

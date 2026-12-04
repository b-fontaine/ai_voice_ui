# 021 — Sources lues et matrice de résolution (T05, 2026-12-04)

Faits relevés à la source le 2026-12-04, avant toute montée. Ils seront consignés dans `knowledge/` à la clôture (T93, kb-curate) ; 020 complétera.

## 1. Flutter 3.50 / Dart 3.14
- **Material et Cupertino découplés** : la page des changements cassants de 3.50 demande de migrer vers les paquets autonomes `material_ui` et `cupertino_ui` (PR « Deprecate design libraries » #192957, « Deprecate decoupled localizations, add dart fixes » #192954). Source : https://docs.flutter.dev/release/breaking-changes, https://docs.flutter.dev/release/release-notes/release-notes-3.50.0 (lues en partie ; le guide `/release/breaking-changes/material-ui-and-cupertino-ui` n'a pas été lu).
- Mesuré par la revue du plan sur une copie : **116 `deprecated_member_use`** (genesis_canvas 45, feature_canvas 41, shared_design_system 27, genesis_widgetbook 2, real_fonts 1), aucun autre diagnostic.
- **`material_ui` 1.12.0** (éditeur flutter.dev ; dépend de `cupertino_ui ^1.0.0`, `flutter_localizations`, `intl ^0.20.2`). Migration selon son README (https://pub.dev/packages/material_ui) :
  1. `dart fix --apply --code=migrate_design_widgets` (réécrit les imports en `package:material_ui/material_ui.dart`) — **et non** `--code=deprecated_member_use` comme l'écrivait la revue du plan ;
  2. localisations : `GlobalMaterialLocalizations` ;
  3. sous-arbres hérités qui importent encore `flutter/material.dart` : les envelopper dans **`MaterialUiCompatibilityBridge`**, qui fait le pont pour `ThemeData` et `MaterialLocalizations`. C'est la parade prévue pour les widgets `genui` 0.10.4 (types distincts, déduit de l'existence du pont : le README ne le dit pas explicitement).
- Gabarit Linux : « Never use a header bar in the Linux application template » (#190120) ; aucun changement CMake relevé. À constater par `flutter build linux` (T10).
- **Dart 3.14.0** (2026-11-11) : rien qui touche le dépôt d'après la lecture (retraits dans `dart:isolate` expérimental, SIMD, `dart:mirrors` déprécié, lint `future_sync_value`, commande `dart migrate`). Source : https://dart.dev/changelog (lue en partie).

## 2. Paquets Dart (changelogs des archives pub.dev)
| Paquet | De → vers | Contenu | Effet attendu ici |
|---|---|---|---|
| `bloc` | 9.2.1 → 9.2.2 | dépendances, options d'analyse | aucun |
| `flutter_bloc` | 9.1.1 → 9.1.2 | `bloc_lint` 0.4, `BlocListener` sans `child` | aucun |
| `bloc_concurrency` | 0.3.0 → 0.3.1 | **`droppable`** : propagation d'erreur corrigée, flux fermé quand la source finit en cours d'événement, annulations concurrentes | `droppable()` utilisé par `CanvasActionBloc`, `ProtocolFeedBloc`, `VoiceSessionBloc` (2 handlers) : surveiller leurs tests en T11 |
| `flutter_webrtc` | 1.6.3 → 1.7.0 | libwebrtc **150.7871.09** sur toutes les plateformes, `webrtc_interface` 1.6.0 et `dart_webrtc` 1.9.0 exigés, paire de candidats ICE sélectionnée, `usernameFragment` | aucune API retirée ; `stop`/`close`/`dispose` non mentionnés ; natif changé → `flutter build linux` + `app-smoke`, voix réelle en 023 |
| `webrtc_interface` | 1.5.1 → 1.6.0 | `onSelectedCandidatePairChanged`, `RTCIceCandidatePair`, `usernameFragment`, sérialisation de `maxRetransmits` 0 | ajouts seulement |
| `bdd_widget_test` | 3.0.4 → 3.0.5 | option `literalParameters` (désactivée par défaut), corrections d'accolades et de plans de scénario | tests générés inchangés attendus |
| `bdd_widget_test` | 3.1.0 | exige `build` ^5 et `build_runner` ≥ 2.17.1 ; « tests générés inchangés » | bloqué (voir § 4) |
| `widgetbook` | beta.14 → beta.15 | correctif : l'arbre de navigation suit le chemin sélectionné (liens profonds) | aucun effet sur les tests attendu |

## 3. Go et a2a-go
- **Go 1.27.4** (2026-11-10) : correctifs de sécurité (cgo, commande `go`, compilateur, éditeur de liens, `net/http`) et correctifs (runtime, `crypto/tls`, `net`…). Source : https://go.dev/doc/devel/release.
- Image `golang:1.27.4` : digest d'index multi-architecture **`sha256:6c84d962396dfb090cedb41e7ec9e9f979888641bb159a317a2bcb11c4f99bd5`** (`docker buildx imagetools inspect`, 2026-12-04). Le digest épinglé pour 1.27.3 (`2920bb…`) n'apparaît plus dans l'index actuel du tag 1.27.3 (`e519d3…`) : le tag a été reconstruit depuis, et l'épinglage par digest protège bien de ce cas.
- **a2a-go 2.8.0** (2026-11-06, https://github.com/a2aproject/a2a-go/releases/tag/v2.8.0), côté client : erreurs JSON-RPC renvoyées sur une réponse non-200 (#559) ; `A2A-Version` comparé et envoyé en Major.Minor (#555) ; `CancelTask` n'échoue plus si l'exécution finit d'abord (#521) et ne passe plus la tâche en FAILED quand les relances s'épuisent (#522) ; événements de statut et d'artefact en cache acceptés (#508) ; reprise d'erreur des intercepteurs de flux (#507).
- **a2a-go 2.9.0** (2026-11-17, https://github.com/a2aproject/a2a-go/releases/tag/v2.9.0), « Behavior Changes » :
  - client : **une erreur HTTP JSON-RPC sans corps JSON-RPC devient un `*a2a.Error`** (`ErrUnauthenticated` pour 401, `ErrUnauthorized` pour 403, `ErrServerError` sinon) au lieu d'une erreur simple (#595) → touche `classify` de `orchestrator/internal/adapter/a2aclient/agent.go` ;
  - client : **une réponse de flux de type inconnu est ignorée** au lieu de terminer le flux en erreur (#532) → touche `handle` (type inconnu → `AgentProtocol` aujourd'hui) ;
  - serveur : historique limité à `Config.HistoryLength` ; `contextId` de l'exécution posé sur une réponse Message qui n'en a pas, `taskId` effacé ; push config absente → `TaskNotFound` ; `NewAgentCardEnforcer` refuse une push config si la carte ne la gère pas. **Sans effet ici** : l'exécuteur (`agents/internal/kit/executor.go`) ne lit pas l'historique, l'adaptateur rejette les réponses Message, aucune push config n'est utilisée.
- a2a-go 2.9.0 exige `go 1.26.0` et monte par MVS `x/mod` v0.41.0, `x/sync` v0.23.0, `x/net` v0.60.0, `x/sys` v0.48.0, `x/text` v0.42.0.
- Dernières versions `golang.org/x` (proxy, 2026-12-04) : `crypto` v0.59.0, `mod` v0.43.0, `net` v0.63.0, `sync` v0.25.0, `sys` v0.50.0, `text` v0.44.0, `tools` v0.53.0 (orchestrator : crypto, mod, net, sync, sys, text, tools ; agents : mod, net, sync, sys, text, tools).

## 4. Matrice de résolution (SDK 3.50.1, `flutter pub get --dry-run`, copie neuve par essai)
Base : 19 `pubspec.yaml` alignés (sdk 3.14.0, flutter 3.50.1) et `test` 1.32.0 → `pub get` OK.

| Essai | Résultat |
|---|---|
| `bloc` 9.2.2, `flutter_bloc` 9.1.2, `bloc_concurrency` 0.3.1 | ✅ |
| `flutter_webrtc` 1.7.0 | ✅ |
| `bdd_widget_test` 3.0.5 | ✅ |
| `bdd_widget_test` 3.1.0 | ❌ `build` ^5 contre `injectable_generator` 3.1.3 (`build` ^4.0.4) |
| `build_runner` 2.17.1 | ❌ `build` 5 contre `widgetbook` (toutes versions ≥ 4.0.0-alpha.5 : `build` ^4) |
| `bdd_widget_test` 3.1.0 + `build_runner` 2.17.1 | ❌ même cause (`widgetbook`) |
| `widgetbook` 4.0.0-beta.15 | ✅ |
| ensemble retenu (bloc ×3, `flutter_webrtc` 1.7.0, `bdd_widget_test` 3.0.5, `widgetbook` beta.15) | ✅ |
| `material_ui` 1.12.0 (ajout) | ✅ |
| `bloc_test` 10.0.1 (ajout, **non adopté**) | ✅ se résout désormais (le plafond `test_api` de 3.47 a disparu) |

Script : rejouable depuis la session (copie `git archive` de HEAD, aucun fichier du dépôt modifié).

## 5. Erreurs du relevé de 020 à corriger (T93)
- `test` 1.33.0 n'est pas « la version imposée par le SDK » : elle exige `test_api` 0.7.15, le SDK 3.50.1 épingle 0.7.14 → **1.32.0**.
- `build_runner` 2.17.1 et `bdd_widget_test` 3.1.0 ne se résolvent pas dans ce dépôt (`build` 5) tant que `injectable_generator` et `widgetbook` restent en `build` 4.

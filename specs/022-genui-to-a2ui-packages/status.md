# 022 — État

- **Étape** : Refactorisation
- **Tentatives** : 0/3
- **Tâche en cours** : —
- **Fichiers touchés** (tâche en cours) : —
- **Branche** : feat/022-genui-to-a2ui-packages
- **Backlog** : après le talk (pdr-0092)
- **Dépend de** : 021
- **Mis à jour** : 2026-12-04

## Journal
| Date | Étape | Fait | Preuve (journal gate.sh, capture) |
|---|---|---|---|
| 2026-12-04 | — | `spec.md` rédigée hors boucle par l'assistant à la demande du porteur, à partir du relevé `specs/020-post-talk-knowledge-refresh/research.md` | — |
| 2026-12-04 | Définir | `plan.md` et `tasks.md` écrits. Versions relevées sur pub.dev : `a2ui_core` 0.10.0 et `a2ui_flutter` 0.6.0 sont les dernières, donc Q-96 ne bloque pas. Choix d'architecture : le décodage passe du convertisseur au gate (décodage → validateur → moteur), pour que les refus de version et de champ inconnu soient visibles au panneau (spec, points 1 et 2). Couture `genesis_engine.dart`. PR #9 lue en référence (ref locale `pr-9-a2ui`), sans fusion | `plan.md`, `tasks.md` |
| 2026-12-04 | Revue du plan | architect-reviewer (Opus, mode PLAN) : **À AMENDER**, avec 1 point bloquant et 5 importants. P1 à P8 sont intégrés à `plan.md` et `tasks.md`. Pas de question nouvelle pour le porteur | verdict ci-dessous |
| 2026-12-04 | Gherkin | T01 : `product/functional/features/a2ui-engine-022.feature` (E-01, E-02). T03 : pdr-0096 remplace pdr-0018 pour les paquets. T02 : `apps/genesis_canvas/test/acceptance/moteur_a2ui.feature` automatisé. **Rouge pour la bonne raison.** E-01 échoue sur « Délai de 10000 ms dépassé : le panneau protocole doit marquer un message « refusé » » (journal `Message ignoré : message A2UI refusé` : le convertisseur jette le message « 1.0 » avant le validateur). E-02 échoue sur « Found 1 widget with key [<'surface-kpi'>] … la surface kpi ne doit pas être affichée » (le champ inconnu est accepté par `a2ui_core` 0.1.1 et par le validateur). Le code de refus est déjà affiché par `_RefusedMark` dans le panneau, sans changement de production | `.omc/state/loop/gates/20261204-224303-unit-flutter.log` (`--unit flutter`, 8 contrôles, vert) |
| 2026-12-04 | TDD | T10 faite. Le décodage passe du convertisseur au gate, et le validateur prend `decodable:`, sur l'ancien moteur. Tests d'abord, rouges par assertion : gate « v0.8 » → `Actual: []` ; refus du décodeur sur une surface active → `accepted` ; validateur (a)(b) → `Actual: <null>` ; convertisseur → `Actual: <null>` ; journal → `<false>`. Le test (c) `too_large` était déjà vert (caractérisation). E-01 passe au vert ; E-02 reste rouge, comme attendu jusqu'à T11. Acceptation : +138 −1 (E-02). Écarts au plan : le gate décode une copie modifiable du brut (genui modifie en place, et le brut du journal est gelé) ; `features/canvas` dépend de `shared_core` ; `a2ui_core` et `shared_core` sont retirés de `voice_session`, `a2ui_core` de `entities/session` ; `diagnostics_test` attend `Message A2UI refusé : bad_operation` | `.omc/state/loop/gates/20261204-225455-unit-flutter.log` (`--unit flutter`, 39 contrôles, vert) |
| 2026-12-04 | TDD | T11 faite : passage à `a2ui_core` 0.10.0 et `a2ui_flutter` 0.6.0, `genui` retiré (pubspecs, lock, imports). Tests d'abord, rouges par assertion contre une coquille `GenesisEngine` : décodeur `"v0.9.1"`/`"1.0"` → `returned DeleteSurfaceMessage` ; `genesis_engine_test` → `Actual: []`, `read` → `<null>`, `onError` vide ; contrat → `['aucune surface créée']` ; `bound_item_test` → `Found 0 widgets` ; `canvas_bloc_test` → `Expected skeleton, Actual components` ; watcher → `<1>`/`<0>`. **`strict` partout** : 17 exemples du contrat et journaux act1, act2, act3 et crashlist sans aucune erreur. Acceptation 139/139, E-01 et E-02 verts. Aucun golden changé. Registre Linux sans `audioplayers_linux` ni `url_launcher_linux`, et aucune référence ailleurs. Écarts au plan : `MessageProcessor.dispose()` existe en 0.10.0 et sert à `GenesisEngine.dispose` ; `clear()` passe par un `DeleteSurfaceMessage` ; l'ordre entre `_engineErrors.dispose` et `engine.dispose()` n'est garanti que par l'ordre du code ; le squelette s'affiche pour une surface absente du moteur (avance sur T14) | `.omc/state/loop/gates/20261204-231233-unit-flutter.log` (`--unit flutter`, porte limitée aux 6 paquets touchés, qui sont les seuls à importer le moteur ; vert) |
| 2026-12-04 | TDD | T12 et T13 faites, commit `a3caf08`. Leurs tests sont **verts dès l'écriture : ce sont des caractérisations, pas un rouge TDD**. Aucun code de production n'a changé. T12 (`a2ui_gate_test`) : un champ inconnu donne `bad_operation`, avec compensation sur une surface active ; une sonde jetable montre que le refus vient du décodeur. T13 (`genesis_canvas_page_reset_order_test.dart`) : (a) seek arrière, (b) « Recommencer », (c) « Remettre à vide » suivi aussitôt d'un `createSurface` de même id, à chaque fois sans erreur du moteur et avec la surface rendue ; (d) l'acte 2 met à jour sur place (même `State<A2uiSurface>`). Le sous-agent a vérifié les tests par mutation : avec `_onReset` retardé, (a), (b) et (c) échouent sur `INTEGRITY_ERROR` ; le code est restauré à l'identique. **À examiner en revue** : l'ordre tient par le nombre d'étapes asynchrones, pas par la structure du code ; la remise à vide ne passe pas par le flux du Bloc, faute d'échec | `.omc/state/loop/gates/20261204-231804-unit-flutter.log` (`--unit flutter`, 13 contrôles, vert, relu) ; acceptation 139/139 selon le sous-agent |
| 2026-12-04 | TDD | T14, T15 et T16 faites, commit `93ae9a2`. **T14**, cas réel : un `updateComponents` sans composant `root` passe le validateur du client, mais le moteur le refuse en `strict` (« Missing root component »). Le panneau le montre « accepté », une seule ligne d'erreur part sur `errorSink`, le squelette reste affiché et le mode capture sort avec le code 1. Le `CanvasBoard` affiche le squelette pour une surface absente du moteur. Ces tests sont **verts d'emblée (caractérisation)**, car T11 avait déjà fait le travail. **T15** : la **copie profonde du gate est retirée**. `DataModel._own` copie déjà les valeurs, et `fromJson` accepte une Map gelée ; un nouveau test le prouve (brut gelé décodé et appliqué, journal inchangé après `dataModel.set`, rejeu identique). Un seul rouge observé : l'ancien test `a2ui_gate_test.dart:388`, qui supposait un message décodé modifiable (hypothèse de genui), lève maintenant `UnsupportedError`. Ce test est supprimé et remplacé par le nouveau. **T16** : rouge à la compilation (`GenesisSurfaceHost.engineOf` absent), puis 19 tests verts : 6 composants × 3 états sans erreur moteur, et moteur libéré au démontage. La contre-épreuve sans `dispose` échoue (`Actual: ['kpi']`) | `.omc/state/loop/gates/20261204-232712-unit-flutter.log` (`--unit flutter`, 27 contrôles, vert, relu) |
| 2026-12-04 | TDD terminée | Toutes les tâches T10 à T16 sont cochées. `gate.sh --full` vert sur arbre propre, 67 contrôles, acceptation comprise | `.omc/state/loop/gates/20261204-233024-full.log` |
| 2026-12-04 | Revue | architect-reviewer (Opus, mode CODE) sur `git diff loop...HEAD` : **À REFACTORISER**, sans point bloquant. 2 points importants (R1, R2), 4 mineurs (R3 à R6). Aucun conflit avec une PDR. Q-95 est à clore ou à reformuler à la Clôture, par le porteur | rapport ci-dessous |

## Revue d'architecte
<!-- Verdict et R1…Rn ; cocher celles appliquées. -->
### Revue du plan (2026-12-04, mode PLAN) — À AMENDER
- [x] **P1** (bloquant) : pas de `refuse` sans état. Le gate décode, puis appelle `check(raw, …, decodable:)`. Les règles sans état suivent l'ordre du Go (`too_large` avant `bad_version`…). Un refus du décodeur donne `bad_operation` avec compensation, et un `createSurface` ainsi refusé n'est pas inscrit. Intégré au plan (§ Ordre de passage) et à T10.
- [x] **P2** (important) : `GenesisEngine` devient une classe `final` (`apply`, `surfaceOf`, `surfaceIds`, `read`, `onError`, `clear` sur une copie, `dispose` → `model.dispose()`) au lieu d'un typedef.
- [x] **P3** (important) : la page reçoit **un** `catalog`, construit `GenesisEngine(catalog:)` et ferme dans l'ordre `_bloc.close` → `_engineErrors.dispose` → `engine.dispose()`, avec un test d'ordre. L'hôte Widgetbook libère son moteur dans `State.dispose`.
- [x] **P4** (important) : T11 se fait en trois temps (dépendances, tests rouges par assertion sur la nouvelle API, portage) pour que les tests des points 2 à 7 échouent d'abord.
- [x] **P5** (important) : tests de page pour seek arrière, « Recommencer » et « Remettre à vide » suivi d'un `createSurface` vivant de même id, avec zéro erreur du moteur (T13).
- [x] **P6** (important) : `strict` partout, une seule configuration ; test de tous les exemples du contrat et des journaux des actes 1 à 3. Message accepté par le validateur puis refusé par le moteur : pas de compensation, Bloc figé, ligne d'erreur, code 1. Tranché par l'assistant (pdr-0062), testé en T14.
- [x] **P7** (mineur) : le risque `material_ui` est réduit (le conteneur ne rend rien de Material) ; squelette piloté par la phase du Bloc ; `message` retiré des entrées de `A2uiReplaySource` ; test de `hasCreateSurface`.
- [x] **P8** (mineur) : la PDR qui remplace pdr-0018 avance en T03, avant T11.

### Revue du code (2026-12-04, mode CODE) — À REFACTORISER
Conforme sur :
- les couches : plus aucun `a2ui_*` dans `entities/session`, `voice_session` ni `CanvasState` ;
- la DI et `getIt` à la racine, le Bloc seul et les transformers explicites ;
- l'ordre de pdr-0096 D3/D4 (accepté ⇒ décodable), le retrait de la copie profonde et NFR-10 ;
- l'absence de `skip`/`only`/TODO et de mock hors frontière.

- [ ] **R1** (important) : la remise à vide doit passer **dans le même flux** que les messages.
  - **Problème.** Les messages passent par `emit.onEach` (handler `restartable`), la remise à vide par le handler `sequential` de `CanvasCommand` : rien n'ordonne les deux. L'ordre ne tient que par le nombre de microtâches (T13), et cela dans les deux sens. Un message accepté avant `_gate.reset()` mais encore en mémoire peut être appliqué après `clear()`, ce qui donne `INTEGRITY_ERROR` au `createSurface` suivant.
  - **Refactorisation.**
    - `A2uiGate.accepted` devient `Stream<CanvasCommand>` ; il émet `A2uiMessageReceived` pour les messages et les compensations.
    - `reset()` remet le validateur à zéro, puis pousse `CanvasResetRequested` dans `_accepted` et rend `true` si le flux est ouvert.
    - `CanvasSourceSubscribed.messages` devient `Stream<CanvasCommand>`, et `onEach` délègue à `_onCommand`.
    - `_clearScene` n'ajoute `CanvasResetRequested` au Bloc que si `reset()` rend `false`.
  - **Test d'abord** : Bloc branché sur le gate, avec `createSurface kpi`, `reset()`, `createSurface kpi` dans le même tour. Attendu : zéro erreur et `surfaceIds == ['kpi']`. Plus une variante « message en mémoire avant le reset ». Les tests T13 restent.
- [ ] **R2** (important) : `apps/genesis_canvas/test/architecture/workspace_dependency_rules_test.dart:99`. Test d'architecture : `a2ui_core` n'est permis que dans `shared_core`, `feature_canvas` et `apps/*` ; `a2ui_flutter` que dans `feature_canvas` et `apps/*` (pdr-0096 D3).
- [ ] **R3** (mineur) : `genesis_canvas_page.dart:802`, `_engine.dispose()` passe dans `_step('moteur A2UI', …)`.
- [ ] **R4** (mineur) : la constante `'v0.9'` est copiée trois fois (`genesis_engine.dart:33`, `a2ui_gate.dart:41`, `a2ui_decoder.dart:20`). Exposer `A2uiDecoder.version` et l'utiliser partout ; le validateur de `entities/catalog` garde la sienne.
- [ ] **R5** (mineur) : `a2ui_gate.dart:78`, la copie superficielle `Map.from(entry.raw)` dans `replayEvents` est inutile depuis T15.
- [ ] **R6** (mineur) : l'ordre `_engineErrors.dispose` → `engine.dispose()` n'a pas d'effet observable. Retirer cette exigence du plan (§ Ordre de fermeture) et de la doc de `_shutdown` (étape 8).
- Suite documentaire, sans code : Q-95 (`FallbackWidget` de genui, disparu) est à clore ou à reformuler par le porteur, à signaler à la Clôture.


## Questions pour le porteur
<!-- Q-xx créées : ce qui est bloqué, ce qui continue. -->

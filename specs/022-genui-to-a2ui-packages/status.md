# 022 — État

- **Étape** : TDD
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


## Questions pour le porteur
<!-- Q-xx créées : ce qui est bloqué, ce qui continue. -->

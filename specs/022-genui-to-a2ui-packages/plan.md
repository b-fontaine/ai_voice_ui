# 022 — Plan technique

> Spec : [`spec.md`](spec.md). Notes : [genui-migration-to-a2ui-packages], [ma-best-practices-review-2026-12], [genui-error-reporting], [genui-multiple-surfaces], [genui-data-model], [genui-custom-catalog-item], [bloc-no-non-serializable-state], [di-no-service-locator]. Produit : pdr-0018, pdr-0053, pdr-0055, pdr-0056, pdr-0057, pdr-0066, pdr-0092 ; [p-ar-frontend], [p-ar-frontend-screen], [p-ar-replay].

## Versions (relevé pub.dev du 2026-12-04, pendant Définir)
- Dernières publiées : `a2ui_core` 0.10.0 et `a2ui_flutter` 0.6.0 : ce sont celles de la spec. Épinglées exactement, sans `^` (pdr-0010).
- [Q-96](../../product/roadmap/open-questions.md) reste ouverte. Elle ne bloque pas 022 : aucune version qui exige `material_ui` n'est publiée.
- `a2ui_flutter` 0.6.0 importe encore `package:flutter/material.dart` (`node_view.dart`, catalogue de base). L'app est passée à `material_ui` 1.12.0 (pdr-0095). Le risque est traité plus bas.

## Où
| Pile | Paquet / module | Couche ou slice | Fichiers créés ou modifiés |
|---|---|---|---|
| Flutter | `packages/shared/core` | shared | `a2ui/a2ui_decoder.dart` (version stricte `"v0.9"` vérifiée avant `AgentToRendererMessage.fromJson`), `replay/a2ui_replay_source.dart` (type renommé), tests et fixtures `components: []` |
| Flutter | `packages/entities/session` | entities | `session_event.dart` : `A2uiEnvelopeReceived` ne porte plus que `raw`, `agent`, `task` (le champ `message` est retiré) ; `a2ui_journal.dart` ne décode plus (test `raw.containsKey('createSurface')`) ; la dépendance `a2ui_core` est retirée |
| Flutter | `packages/entities/catalog` | entities | `GenesisMessageValidator.check(raw, …, decodable:)` : un message que le décodeur refuse passe par les règles sans état (ordre Go), puis donne `bad_operation` avec compensation ; il n'est pas inscrit (revue P1) |
| Flutter | `packages/features/voice_session` | feature | `api/session_event_converter.dart` ne décode plus l'A2UI : il passe `raw` tel quel. Le cas « message A2UI refusé » quitte le convertisseur. La dépendance `a2ui_core` est retirée si plus rien ne l'utilise |
| Flutter | `packages/features/canvas` | feature | `model/a2ui_gate.dart` : décodage → validateur → moteur. Catalogue : `catalog/*.dart` passent de `CatalogItem` à `ComponentImplementation`, `genesis_catalog.dart` à `CatalogImplementation`. Couture : nouvelle classe `engine/genesis_engine.dart` (`GenesisEngine`). `model/canvas_bloc.dart` passe à `MessageProcessor`, `ui/canvas_board.dart` à `A2uiSurface` |
| Flutter | `packages/features/replay` | feature | tests seulement (type renommé) |
| Flutter | `apps/genesis_canvas` | app | `pages/genesis_canvas/genesis_canvas_page.dart` (construit le moteur), `engine_error_watcher.dart` (écoute `model.onError`), `app/genesis_canvas_app.dart`, `linux/flutter/generated_plugin_registrant.*` (régénéré), tests, harnais et steps d'acceptation |
| Flutter | `apps/genesis_widgetbook` | app | `genesis/genesis_surface_host.dart` (`MessageProcessor` + `A2uiSurface`), tests |
| Docs | `product/`, `knowledge/` | — | scénarios nouveaux (Gherkin) ; PDR qui remplace pdr-0018 pour les paquets ; `product/architecture/` ; note des pièges (Clôture) |

Le backend Go n'est pas touché. Il n'émet jamais `components: []` : `backend/agents/internal/kit/a2ui.go` envoie toujours un composant `root`.

## Contrats

### Ordre de passage d'un message A2UI (changement d'architecture)
Aujourd'hui, le convertisseur décode l'A2UI avant le validateur. Un message que le décodeur refuse (version ≠ `"v0.9"`, corps mal formé) est donc ignoré sans trace au panneau du protocole. Avec `a2ui_core` 0.10.0, le décodeur refuse aussi les champs inconnus. Les points 1 et 2 de la spec veulent ces refus **visibles au panneau**. Nouvel ordre, dans `A2uiGate` seulement :

1. **Décodage** par `A2uiDecoder.decode(raw)`, sans état : version stricte et structure vérifiée par le moteur. Le gate garde le résultat (`decoded` ou `null`). Il ne choisit lui-même **aucun** code.
2. **Validation** par `GenesisMessageValidator.check(raw, agent:, task:, decodable: decoded != null)` (revue P1).
   - Les règles sans état s'appliquent dans l'ordre du validateur Go : `too_deep` → `too_large` → `bad_version` → `bad_operation` → `bad_surface_id` → … → `bad_property`. Les codes restent ceux du Go : un message `"1.0"` trop gros sort en `too_large`, et `components: []` sort avec le code de comptage.
   - Si ces règles passent mais que `decodable` est faux, le verdict est `rejected(bad_operation)`.
   - Ce refus suit la **même compensation** que tout autre refus sur une surface active : elle est retirée et bloquée (pdr-0056, A2 du plan 007).
   - Un `createSurface` refusé ainsi n'est pas inscrit au registre.
   - Les règles à état ne s'appliquent qu'ensuite.
   - Il n'y a pas de méthode `refuse` : `entities/catalog` reste en Dart pur, avec un simple booléen en entrée.
3. **Moteur** : seul un message accepté, déjà décodé, part dans `accepted` (`Stream<AgentToRendererMessage>`).

Conséquences :
- aucun type `a2ui_*` dans `entities/session` ni dans `features/voice_session` ;
- le journal et le rejeu gardent le brut, qui est déjà la source de vérité. Les messages refusés y figurent aussi (pdr-0066 D1). `A2uiJournal.hasCreateSurface`, calculé sur `raw`, compte désormais aussi un `createSurface` refusé par le décodeur, ce qui est cohérent avec D1 (test) ;
- le panneau, l'étagère et `generationTargetOf` lisent déjà `raw` et filtrent sur `accepted` : aucun effet de bord.

`A2uiGate.replayEvents` prend un flux de bruts. `A2uiReplaySource` garde son décodage comme simple contrôle (un fichier de scénario invalide échoue vite), mais ses entrées ne portent plus que `raw` (revue P7).

**Message accepté par le validateur puis refusé par le moteur** (défense en profondeur, cas qui ne devrait pas arriver). Le panneau le montre « accepté », le validateur garde la surface inscrite, le canevas ne change pas (Bloc figé), et `EngineErrorWatcher` écrit une ligne. En mode capture, la sortie se fait avec le code 1. Il n'y a pas de compensation. C'est un détail d'interface tranché par l'assistant (pdr-0062, revue P6), consigné dans la PDR de T03.

### Couture mince autour du moteur (verdict de 020, [ma-best-practices-review-2026-12])
`features/canvas/lib/src/engine/genesis_engine.dart` contient une **classe `final GenesisEngine`** (revue P2), qui enveloppe un `MessageProcessor<ComponentImplementation>` privé :
- `GenesisEngine({required CatalogImplementation catalog})` : un seul catalogue, sans catalogue de base (pdr-0007, pdr-0014), en `ValidationConfig.strict` ;
- `List<ErrorMessage> apply(AgentToRendererMessage message)` passe par `processMessagesWithErrors` et ne lève jamais ;
- `SurfaceModel<ComponentImplementation>? surfaceOf(String id)`, `List<String> get surfaceIds` (dans l'ordre de création), `Object? read(String surfaceId, String path)` ;
- `Subscription onError(void Function(A2uiRendererError) listener)` ;
- `void clear()` : `deleteSurface` sur une **copie** de `allSurfaces` (supprimer en parcourant la collection lève une erreur) ;
- `void dispose()` : `MessageProcessor` n'a pas de `dispose`, donc il appelle `model.dispose()`.

La classe est exportée par le barrel, avec `genesisCatalog`. Elle n'enveloppe ni `ComponentImplementation` ni `ComponentProps` ni `A2uiSurface`.

**Injection (revue P3).** `genesis_canvas_app.dart` construit `genesisCatalog(catalogId: config.catalogId)` et passe **un** `catalog` à la page, au lieu de `catalogs`. La page en tire `catalogId` par `catalog.id` et construit `GenesisEngine(catalog:)`. Les tests qui injectent un catalogue vide (`genesis_canvas_page_test.dart`) passent un `CatalogImplementation(id:, components: [])`. La page reste la seule à appeler `getIt` (pdr-0057). `CanvasBloc`, `CanvasBoard` et `EngineErrorWatcher` reçoivent le `GenesisEngine` par constructeur. L'hôte Widgetbook crée son moteur et le libère dans `State.dispose`.

**Ordre de fermeture** (étape 8 de `_shutdown` dans la page) : le Bloc du canevas est fermé avant la libération du moteur et de sa surveillance (test d'ordre). L'ordre entre `_engineErrors.dispose` et `engine.dispose()` n'a pas d'effet observable, puisque `unsubscribe` après `dispose` ne fait rien. Ce n'est donc pas une exigence (revue du code, R6).

**`strict` partout, pour l'app et les tests, une seule configuration** (revue P6). pdr-0056 a retiré la surface partielle, et chaque `updateComponents` du contrat porte un graphe complet. En T11, un test fait passer par `GenesisEngine`, sans aucune erreur, tous les exemples de `contracts/a2ui/genesis/v1/examples/` et les journaux des actes 1 à 3 (`apps/genesis_canvas/assets/replays/`). Si l'un d'eux est refusé, l'app et les tests passent **ensemble** en `relaxed`, et c'est noté dans `status.md` puis dans la PDR.

### `CanvasBloc`
- Il applique un message par `engine.apply(message)`, qui ne lève jamais d'exception.
- Si la liste d'erreurs est **non vide**, l'état du Bloc ne change pas pour ce message : pas de surface ajoutée, pas de phase avancée. Avec genui, la surface était ajoutée quand même.
- Les erreurs passent aussi par `onError` (point 5).
- `decisionStatus` se lit par `engine.read(checklistSurface, '/checklist')`.
- La remise à vide appelle `engine.clear()`.
- L'état reste sans type `a2ui_*` : seulement des `surfaceId` et des phases.

**Remise à vide et messages qui suivent** (revue P5). genui tolérait un second `createSurface` ; `a2ui_core` le refuse (`INTEGRITY_ERROR`). Or `gate.reset()` est synchrone, alors que `CanvasResetRequested` est traité par un autre handler que `emit.onEach`. Si la remise à vide du moteur arrive **après** le `createSurface` suivant, le canevas finit vide. Aujourd'hui, seule la barrière `Timer.zero` de `ReplayPlayer.seek` l'empêche. Des tests de page (`page_rig`) le couvrent : seek arrière, « Recommencer », « Remettre à vide » suivi aussitôt d'un `createSurface` vivant de même id. Attendu : `EngineErrorWatcher.count == 0` et la surface rendue. Si un test échoue, la remise à vide du moteur passe dans l'ordre du flux du Bloc, par le même handler `sequential`.

### `CanvasBoard`
Il monte `A2uiSurface(surface: engine.surfaceOf(id))`. Une surface sans `root` se rend en `SizedBox.shrink` dans le moteur. Le squelette et l'état neutre restent donc pilotés par la **phase du Bloc**, comme aujourd'hui (revue P7). Si la surface est absente du moteur, le tableau affiche son squelette, jamais une cellule vide muette (point 4).

### Composants `genesis`
- `boundCatalogItem` devient `ComponentImplementation(name, schema: <même S.object {data:{path}}>, builder: (context, node, props, buildChild))`.
- L'objet lié se lit par `props.value('data')`, liaison par `_isDynamicBranch` (piège 2).
- L'identifiant de surface vient de `A2uiSurface.of(context).id` (plutôt `maybeOf`, avec repli).
- Les trois états (sans données, neutre, données) et `_ValueFade` sont inchangés.
- Le schéma reste `{data: {path}}` (contrat `genesis/v1` inchangé, pdr-0055).

### Erreurs du moteur
`EngineErrorWatcher` s'abonne par `engine.onError` et se désabonne au `dispose`. Il compte les erreurs et écrit `Erreur du moteur A2UI : <toJson>` sur `errorSink`. Le code de sortie 1 du mode capture est conservé.

### Configuration
`catalogId` vient toujours de `GENESIS_CATALOG_ID` (pdr-0055). `GenesisCanvasPage.catalogId` se dérive de `catalog.id`.

## Références
- `product/architecture/frontend.md`, `frontend-screen.md`, `replay.md`, `stack.md`, `overview.md`, `security.md` : à mettre à jour à la Clôture.
- Guide officiel `dart_genui_to_1_0.md` et PR #9 (lecture seulement, ref locale `pr-9-a2ui`). Relevé de l'agent du 2026-12-04, en résumé :
  - PR #9 porte les 6 composants par `ComponentImplementation` et `A2uiSurface.of(context).id` ;
  - `processMessagesWithErrors` ;
  - les tests utilisent `find.byType(A2uiSurface)` et `tester.state<State<A2uiSurface>>` ;
  - `canvas_board_fallback_test.dart` (caractérisation Q-95 du `FallbackWidget` de genui, « à supprimer avec genui ») n'est pas couvert par la PR.

## Risques
- **`a2ui_flutter` 0.6.0 en `flutter/material`, l'app en `material_ui`.** Le risque est faible (revue P7). `A2uiSurface` et `NodeView` ne rendent que `SurfaceScope`, `KeyedSubtree` et `SizedBox.shrink`. Les imports Material du paquet sont dans le catalogue de base, qui n'est pas chargé. Contrôle : les goldens et la capture `app-smoke.sh` en Vérification.
- **Montée tout ou rien.** `genui` 0.10.4 exige `a2ui_core ^0.1.0`, donc tous les membres du workspace montent dans le même commit. Parade : T10 découple d'abord sur l'ancien moteur, puis T11 fait la montée mécanique en une tâche, avec la suite existante comme filet.
- **Rendu modifié** (`Column` étirée, `Flex`, `Image`). Le catalogue `genesis` n'utilise aucun composant de base, donc le risque est faible. Les goldens qui changent sont regardés un par un : un écart de rendu est une régression, sauf preuve qu'il vient du conteneur seul.
- **Second `createSurface`.** Le validateur refuse déjà `surface_exists`. Le rejeu et la remise à vide doivent vider **à la fois** le moteur et le validateur. Test : act1 → reset → act1, sans `INTEGRITY_ERROR` (point 3).
- **`DataModel.set` copie.** Un test qui modifiait le message en place doit changer ; le journal redécode depuis le brut (point 6).
- **Plugins Linux** (point 8). Le registre régénéré perd `audioplayers_linux` et `url_launcher_linux`. Il faut vérifier que `tools/loop/app-smoke.sh`, le `Dockerfile` et la CI n'y font pas référence.
- **Taille de T11.** Environ 60 fichiers, mais le port est mécanique (table de correspondance de [genui-migration-to-a2ui-packages]). Si le sous-agent n'arrive pas au vert en une passe, découper par paquet dans l'ordre shared/core → entities → canvas → apps. Les commits intermédiaires ne sont pas possibles (lock commun), donc la tâche reste unique et seul le travail est fractionné.

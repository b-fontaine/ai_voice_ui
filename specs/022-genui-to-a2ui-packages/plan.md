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
| Flutter | `packages/entities/catalog` | entities | `GenesisMessageValidator.refuse(raw, code:, agent:, task:)` : verdict `rejected` **sans état**, pour un message que le décodeur refuse |
| Flutter | `packages/features/voice_session` | feature | `api/session_event_converter.dart` ne décode plus l'A2UI : il passe `raw` tel quel. Le cas « message A2UI refusé » quitte le convertisseur. La dépendance `a2ui_core` est retirée si plus rien ne l'utilise |
| Flutter | `packages/features/canvas` | feature | `model/a2ui_gate.dart` : décodage → validateur → moteur. Catalogue : `catalog/*.dart` passent de `CatalogItem` à `ComponentImplementation`, `genesis_catalog.dart` à `CatalogImplementation`. Couture : nouveau `engine/genesis_engine.dart`. `model/canvas_bloc.dart` passe à `MessageProcessor`, `ui/canvas_board.dart` à `A2uiSurface` |
| Flutter | `packages/features/replay` | feature | tests seulement (type renommé) |
| Flutter | `apps/genesis_canvas` | app | `pages/genesis_canvas/genesis_canvas_page.dart` (construit le moteur), `engine_error_watcher.dart` (écoute `model.onError`), `app/genesis_canvas_app.dart`, `linux/flutter/generated_plugin_registrant.*` (régénéré), tests, harnais et steps d'acceptation |
| Flutter | `apps/genesis_widgetbook` | app | `genesis/genesis_surface_host.dart` (`MessageProcessor` + `A2uiSurface`), tests |
| Docs | `product/`, `knowledge/` | — | scénarios nouveaux (Gherkin) ; PDR qui remplace pdr-0018 pour les paquets ; `product/architecture/` ; note des pièges (Clôture) |

Le backend Go n'est pas touché. Il n'émet jamais `components: []` : `backend/agents/internal/kit/a2ui.go` envoie toujours un composant `root`.

## Contrats

### Ordre de passage d'un message A2UI (changement d'architecture)
Aujourd'hui, le convertisseur décode l'A2UI avant le validateur. Un message que le décodeur refuse (version ≠ `"v0.9"`, corps mal formé) est donc ignoré sans trace au panneau du protocole. Avec `a2ui_core` 0.10.0, le décodeur refuse aussi les champs inconnus. Les points 1 et 2 de la spec veulent ces refus **visibles au panneau**. Nouvel ordre, dans `A2uiGate` seulement :

1. **Décodage** par `A2uiDecoder.decode(raw)`. Il est sans état, avec la version stricte et la structure vérifiée par le moteur. En cas d'échec, `GenesisMessageValidator.refuse` produit une enveloppe `rejected`, avec le code `bad_version` si `version` ≠ `"v0.9"`, sinon `bad_operation` (le code que le validateur donne déjà à un corps mal formé). L'état du validateur ne change pas. L'enveloppe part aux branches (panneau, étagère), puis à `onRejected`.
2. **Validation** par `GenesisMessageValidator.check(raw)`, comme aujourd'hui (règles métier, registre des surfaces, chemins inscriptibles).
3. **Moteur** : seul un message accepté, déjà décodé, part dans `accepted` (`Stream<AgentToRendererMessage>`).

Conséquences : aucun type `a2ui_*` dans `entities/session` ni dans `features/voice_session`. Le journal et le rejeu gardent le brut, qui est déjà la source de vérité (pdr-0066). Le décodage n'a lieu qu'à un seul endroit, la couture.

`A2uiGate.replayEvents` prend un flux de bruts. `A2uiReplaySource` garde son décodage pour échouer vite sur un fichier de scénario invalide (outil de capture), mais le gate ne lit que `raw`.

### Couture mince autour du moteur (verdict de 020, [ma-best-practices-review-2026-12])
`features/canvas/lib/src/engine/genesis_engine.dart` :
- `typedef GenesisEngine = MessageProcessor<ComponentImplementation>` ;
- `GenesisEngine createGenesisEngine({required String catalogId})`, qui construit le processeur sur le seul catalogue `genesisCatalog(catalogId:)`, sans catalogue de base (pdr-0007, pdr-0014), avec `ValidationConfig.strict` ;
- exportés par le barrel avec `genesisCatalog`.

La page (racine de composition, pdr-0057) et l'hôte Widgetbook appellent `createGenesisEngine`. `CanvasBloc` et `CanvasBoard` reçoivent le `GenesisEngine` par constructeur. La couture n'enveloppe ni `ComponentImplementation` ni `ComponentProps` ni `A2uiSurface`.

**`strict` ou `relaxed`** : `strict` partout, car pdr-0056 a retiré la surface partielle et chaque `updateComponents` du contrat porte un graphe complet. Si un exemple du contrat (`contracts/a2ui/genesis/v1/examples/`) ou un journal enregistré est refusé en `strict`, on passe en `relaxed` pour l'app seule, les tests restant en `strict`, et on le note dans `status.md` avec l'erreur.

### `CanvasBloc`
- Il applique un message par `engine.processMessagesWithErrors(message)`, qui ne lève jamais d'exception.
- Si la liste d'erreurs est **non vide**, l'état du Bloc ne change pas pour ce message : pas de surface ajoutée, pas de phase avancée. Avec genui, la surface était ajoutée quand même.
- Les erreurs passent aussi par `model.onError` (point 5).
- `decisionStatus` se lit par `engine.model.getSurface(id)?.dataModel.get('/checklist')`.
- La remise à vide envoie un `DeleteSurfaceMessage(version: v0_9, surfaceId:)` pour chaque surface de `engine.model.allSurfaces`.
- L'état reste sans type `a2ui_*` : seulement des `surfaceId` et des phases.

### `CanvasBoard`
Il monte `A2uiSurface(surface: engine.model.getSurface(id))`. Si la surface est absente du moteur, il affiche son squelette ou son état neutre, jamais un `SizedBox.shrink` muet : c'est le point 4.

### Composants `genesis`
- `boundCatalogItem` devient `ComponentImplementation(name, schema: <même S.object {data:{path}}>, builder: (context, node, props, buildChild))`.
- L'objet lié se lit par `props.value('data')`, liaison par `_isDynamicBranch` (piège 2).
- L'identifiant de surface vient de `A2uiSurface.of(context).id` (plutôt `maybeOf`, avec repli).
- Les trois états (sans données, neutre, données) et `_ValueFade` sont inchangés.
- Le schéma reste `{data: {path}}` (contrat `genesis/v1` inchangé, pdr-0055).

### Erreurs du moteur
`EngineErrorWatcher` s'abonne à `engine.model.onError`, un `EventSource<A2uiRendererError>`, et se désabonne au `dispose`. Il compte les erreurs et écrit `Erreur du moteur A2UI : <toJson>` sur `errorSink`. Le code de sortie 1 du mode capture est conservé.

### Configuration
`catalogId` vient toujours de `GENESIS_CATALOG_ID` (pdr-0055). `GenesisCanvasPage.catalogId` se dérive de `catalogs.single.id`.

## Références
- `product/architecture/frontend.md`, `frontend-screen.md`, `replay.md`, `stack.md`, `overview.md`, `security.md` : à mettre à jour à la Clôture.
- Guide officiel `dart_genui_to_1_0.md` et PR #9 (lecture seulement, ref locale `pr-9-a2ui`). Relevé de l'agent du 2026-12-04, en résumé :
  - PR #9 porte les 6 composants par `ComponentImplementation` et `A2uiSurface.of(context).id` ;
  - `processMessagesWithErrors` ;
  - les tests utilisent `find.byType(A2uiSurface)` et `tester.state<State<A2uiSurface>>` ;
  - `canvas_board_fallback_test.dart` (caractérisation Q-95 du `FallbackWidget` de genui, « à supprimer avec genui ») n'est pas couvert par la PR.

## Risques
- **`a2ui_flutter` 0.6.0 en `flutter/material`, l'app en `material_ui`.** Un widget du moteur peut lire un `ThemeData` de repli (cas de Q-95). Parade : les tests de thème et d'apparence (`theme_test.dart`, `canvas_board_appearance_test.dart`, goldens alchemist) et la capture `app-smoke.sh` en Vérification. Les composants `genesis` restent en `material_ui` ; seul le conteneur `A2uiSurface` vient du moteur. Si un écart visible apparaît, ajouter un ancêtre `Theme` ou le pont, et ne rien toucher à l'UX.
- **Montée tout ou rien.** `genui` 0.10.4 exige `a2ui_core ^0.1.0`, donc tous les membres du workspace montent dans le même commit. Parade : T10 découple d'abord sur l'ancien moteur, puis T11 fait la montée mécanique en une tâche, avec la suite existante comme filet.
- **Rendu modifié** (`Column` étirée, `Flex`, `Image`). Le catalogue `genesis` n'utilise aucun composant de base, donc le risque est faible. Les goldens qui changent sont regardés un par un : un écart de rendu est une régression, sauf preuve qu'il vient du conteneur seul.
- **Second `createSurface`.** Le validateur refuse déjà `surface_exists`. Le rejeu et la remise à vide doivent vider **à la fois** le moteur et le validateur. Test : act1 → reset → act1, sans `INTEGRITY_ERROR` (point 3).
- **`DataModel.set` copie.** Un test qui modifiait le message en place doit changer ; le journal redécode depuis le brut (point 6).
- **Plugins Linux** (point 8). Le registre régénéré perd `audioplayers_linux` et `url_launcher_linux`. Il faut vérifier que `tools/loop/app-smoke.sh`, le `Dockerfile` et la CI n'y font pas référence.
- **Taille de T11.** Environ 60 fichiers, mais le port est mécanique (table de correspondance de [genui-migration-to-a2ui-packages]). Si le sous-agent n'arrive pas au vert en une passe, découper par paquet dans l'ordre shared/core → entities → canvas → apps. Les commits intermédiaires ne sont pas possibles (lock commun), donc la tâche reste unique et seul le travail est fractionné.

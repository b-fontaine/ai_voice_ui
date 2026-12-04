---
id: genui-architecture
title: Architecture a2ui_core / a2ui_flutter — MessageProcessor, SurfaceGroupModel, A2uiSurface
tags: [genui, a2ui, a2ui_core, a2ui_flutter, architecture, api]
status: verified
updated: 2026-12-04
sources: [https://pub.dev/packages/a2ui_core/versions/0.10.0, https://pub.dev/packages/a2ui_flutter/versions/0.6.0, https://github.com/a2ui-project/a2ui/blob/main/.agents/skills/a2ui-migration/references/dart_genui_to_1_0.md]
links: [genui-overview, genui-multiple-surfaces, genui-user-actions, genui-error-reporting, genui-migration-to-a2ui-packages, genui-custom-llm-adapter]
---
# Un moteur sans Flutter (`MessageProcessor`) et un widget de rendu (`A2uiSurface`)

`a2ui_core` reçoit du JSON A2UI déjà décodé et tient l'état des surfaces ; `a2ui_flutter` rend une surface. Il n'y a plus de transport ni de façade de conversation : l'app décide comment le JSON arrive et où partent actions et erreurs.

```dart
final processor = MessageProcessor<ComponentImplementation>(
  catalogs: [myCatalog],                       // CatalogImplementation, id obligatoire
  validationConfig: ValidationConfig.relaxed,  // une surface streamée échoue en strict
  reportErrorsOnly: true,                      // erreurs sur onError, pas d'exception
);
final subs = [
  processor.model.onSurfaceCreated.subscribe(_add),   // SurfaceModel
  processor.model.onSurfaceDeleted.subscribe(_remove), // surfaceId
  processor.model.onAction.subscribe(_sendAction),     // A2uiRendererAction
  processor.model.onError.subscribe(_sendError),       // A2uiRendererError
];
processor.processMessages(jsonDecode(body)); // une enveloppe, une liste ou {"messages": [...]}
// rendu
A2uiSurface(key: ObjectKey(surface), surface: surface);
```

## Flux (a2ui_core 0.10.0, a2ui_flutter 0.6.0)
1. L'app décode le JSON et appelle `processMessages` (ou `processMessagesWithErrors`, qui renvoie les `ErrorMessage` au lieu de lever).
2. Le processeur valide l'enveloppe (`AgentToRendererMessage.fromJson`), puis le contenu contre le catalogue, **avant** d'appliquer le message.
3. `SurfaceGroupModel` (`processor.model`) crée, met à jour ou supprime les `SurfaceModel` (`dataModel`, `componentsModel`, `onAction`, `onError`).
4. `A2uiSurface` résout les nœuds et appelle le `builder` de chaque `ComponentImplementation` ; un nœud se reconstruit quand ses propres props changent.
5. Une action part sur `processor.model.onAction` ; l'app construit `ActionMessage(version:, action:).toJson()` et l'envoie (voir [genui-user-actions]).

- Pas d'événement « composants mis à jour » : `A2uiSurface` se redessine seule.
- `processor.addCatalog(catalog)` (depuis `a2ui_core` 0.9.0) ajoute un catalogue après construction ; `processor.catalogs` reste non modifiable.
- Une app qui interroge elle-même un modèle passe par `a2ui_agent` (`A2uiGenerator`, flux de réponse analysé) ; une app dont le backend renvoie du JSON A2UI n'en a pas besoin.
- Le README d'`a2ui_flutter` fait monter la surface sous `MaterialApp` : les composants d'entrée de base exigent un ancêtre `Material`.

⚠️ Pièges
- Sans `reportErrorsOnly: true`, `processMessages` **lève** l'`A2uiError` après l'avoir signalée, et le reste du lot n'est pas appliqué.
- Libérer : `unsubscribe()` de chaque `Subscription`, puis `processor.dispose()` (qui émet `onSurfaceDeleted` pour chaque surface).
- Ne pas mettre `MessageProcessor`, `SurfaceModel` ni `DataModel` dans l'état d'un Bloc (mutables, non sérialisables) : ne propager que des ids.

## `genui` 0.10.4 (historique jusqu'à la migration du code)
- Trois rôles : moteur `SurfaceController`, transport `Transport`/`A2uiTransportAdapter` (`addChunk`), façade `Conversation` (`sendRequest`, `events`).
- Rendu par `Surface(surfaceContext: controller.contextFor(id))` ; actions et erreurs sur `controller.onSubmit` en `ChatMessage`.
- Correspondances complètes : [genui-migration-to-a2ui-packages].

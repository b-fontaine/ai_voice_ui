---
id: genui-multiple-surfaces
title: Surfaces multiples — ids, cycle de vie, rendu (a2ui_core)
tags: [genui, a2ui, a2ui_core, surface, layout]
status: verified
updated: 2026-12-04
sources: [https://github.com/google/A2UI/blob/main/specification/v0_9_1/docs/evolution_guide.md, https://pub.dev/packages/a2ui_core/versions/0.10.0, https://pub.dev/packages/a2ui_flutter/versions/0.6.0, https://github.com/a2ui-project/a2ui/blob/main/.agents/skills/a2ui-migration/references/dart_genui_to_1_0.md]
links: [genui-architecture, genui-a2ui-messages, genui-error-reporting, genui-conversation-events, genui-prompt-builder]
---
# Une surface = une zone d'UI identifiée par `surfaceId`

L'agent crée, met à jour et supprime des surfaces indépendantes. L'app affiche une `A2uiSurface` par surface active, à l'endroit de son choix (liste, panneau latéral, feuille…).

```dart
final surfaces = <SurfaceModel<ComponentImplementation>>[];
processor.model.onSurfaceCreated.subscribe((s) => setState(() => surfaces.add(s)));
processor.model.onSurfaceDeleted.subscribe((id) => setState(() => surfaces.removeWhere((s) => s.id == id)));
// build
for (final s in surfaces) A2uiSurface(key: ObjectKey(s), surface: s);
```

- `processor.model.getSurface(id)` rend `null` tant que `createSurface` n'a pas réussi ; `allSurfaces` garde l'ordre de création (pas de déplacement à la mise à jour).
- Chaque `SurfaceModel` a son `dataModel`, son `protocolVersion` et son catalogue (`defaultCatalog`, fixé par le `catalogId` de `createSurface`).
- Pas de `defaultBuilder` : un emplacement qui doit montrer un repli avant `createSurface` accepte un `SurfaceModel?` et rend son propre widget quand il est `null`. Une surface sans `root` ne rend rien.

## Stratégie de nommage (opinion)
Pour un affichage piloté par la voix, utiliser des ids sémantiques et stables (`main`, `detail`, `form_rdv`). Faire de « une seule surface principale remplacée » la règle par défaut, et réserver le multi-surface aux panneaux contextuels.

⚠️ Pièges (`a2ui_core` 0.10.0, `lib/src/processing/processor.dart`)
- Un **second `createSurface`** sur un id existant lève `A2uiIntegrityError` (`INTEGRITY_ERROR`, « Surface … already exists ») : envoyer `deleteSurface` d'abord (réutiliser un id après suppression est permis par A2UI v0.9.1).
- Un `updateComponents` ou `updateDataModel` pour une surface **inconnue** est aussi un `INTEGRITY_ERROR` : plus de mise en tampon. Si le backend peut réordonner, mettre en tampon côté app jusqu'au `createSurface`.
- Sans `reportErrorsOnly: true`, le premier refus interrompt le reste du lot passé à `processMessages`.
- `deleteSurface` d'un id inconnu est ignoré sans erreur.
- Un agent qui ne fait que créer (prompt « chat ») accumule les surfaces si l'app ne les supprime pas.

## `genui` 0.10.4 (historique jusqu'à la migration du code)
- `ConversationSurfaceAdded`/`Removed`, `controller.activeSurfaceIds` (une surface mise à jour passait en fin de liste), `Surface(defaultBuilder:)`.
- Les updates reçues avant `createSurface` étaient mises en tampon (`pendingUpdateTimeout`, 1 min) ; un `createSurface` en double était déjà une erreur depuis 0.10.

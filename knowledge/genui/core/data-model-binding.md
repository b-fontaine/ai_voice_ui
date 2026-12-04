---
id: genui-data-model
title: DataModel et data binding (chemins JSON Pointer) — a2ui_core
tags: [genui, a2ui, a2ui_core, data-binding, state]
status: verified
updated: 2026-12-04
sources: [https://github.com/google/A2UI/blob/main/specification/v0_9_1/docs/a2ui_protocol.md, https://a2ui.org/concepts/data-binding/, https://pub.dev/packages/a2ui_core/versions/0.10.0, https://pub.dev/packages/a2ui_flutter/versions/0.6.0, https://github.com/a2ui-project/a2ui/blob/main/.agents/skills/a2ui-migration/references/dart_genui_to_1_0.md]
links: [genui-a2ui-messages, genui-user-actions, genui-custom-catalog-item, genui-migration-to-a2ui-packages, genui-a2ui-v1-rc]
---
# Chaque surface a un `DataModel` ; une propriété s'y lie par `{"path": ...}`

Une propriété de composant A2UI v0.9 est soit un littéral JSON, soit un objet `{"path": "/user/name"}` (JSON Pointer) lié au `DataModel` de la surface (`{"@path": ...}` en v1.0, voir [genui-a2ui-v1-rc]).

```json
{"id": "name", "component": "TextField", "label": "Nom", "value": {"path": "/contact/firstName"}}
```

- **Écriture côté agent :** `updateDataModel {surfaceId, path, value}` remplace la valeur au chemin. Sans `path`, ou avec `/`, tout le modèle est remplacé ; `value` absent ou `null` supprime la clé.
- **Écriture côté utilisateur :** les inputs liés écrivent dans le modèle via `props.writable('value')?.set(v)` (null si l'agent a donné un littéral).
- **Lecture dans un composant :** `props.string/number/boolean/list/value('key')` rendent la valeur résolue (null si absente ou d'un autre type). Le `builder` est relancé quand une propriété liée change.
- **Lecture hors composant :** `processor.model.getSurface(id)?.dataModel` : `get(path)` → `Object?`, `has`, `set`, `watch<T>(path)` → `ReadonlySignal<T?>`, `subscribe<T>(path, onChange)`.
- **Chemins :** chaînes JSON Pointer (plus de classe `DataPath`) ; un échappement invalide lève `A2uiDataError`. Dans un template de liste, les chemins relatifs se résolvent par rapport à l'élément courant.
- **Fonctions** (`formatString`, `formatDate`, `required`, `email`…) : évaluées côté client (`{"call": ..., "args": ...}`).

⚠️ Pièges (vérifiés dans le code d'`a2ui_core` 0.10.0 sauf mention)
- **`DataModel.set` copie en profondeur** la valeur reçue (`_own`, `lib/src/core/data_model.dart`) : un message décodé n'est plus modifié par une écriture ultérieure de sous-chemin.
- **Un objet lié entier se lit par `props.value('data')`** : le binder traite comme liaison toute branche de schéma d'objet qui déclare une propriété `path` (sans `componentId`) (`_isDynamicBranch`, `lib/src/resolution/generic_binder.dart`).
- `subscribe` ne se déclenche pas pour la valeur courante : la lire une fois après l'abonnement (guide de migration).
- Une valeur d'input non liée n'est écrite nulle part : garder un état local dans le widget, ou demander à l'agent de la lier (guide de migration).
- `watch` met ses signaux en cache par `WeakReference` : garder une référence tant qu'un écouteur est attaché (guide de migration).
- Le modèle ne remonte à l'agent que dans le `context` d'une action, ou si `createSurface.sendDataModel: true` (`processor.getRendererDataModel(...)`).

## `genui` 0.10.4 (historique jusqu'à la migration du code)
- Lecture par `controller.contextFor(id).dataModel` et widgets `BoundString`/`BoundObject` ; `getValue<T>` levait `DataModelTypeException`.
- `DataModel.set` rangeait la valeur **par référence** : une écriture de sous-chemin modifiait le message déjà transmis, d'où la règle « garder le JSON brut et redécoder à chaque injection » (observé sur 0.10.4).
- Un `updateDataModel` seul mettait à jour les `BoundObject` abonnés sans reconstruire la surface (observé sur 0.10.4).

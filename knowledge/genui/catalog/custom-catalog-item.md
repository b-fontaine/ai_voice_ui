---
id: genui-custom-catalog-item
title: Créer un composant de catalogue (ComponentImplementation : schéma + builder)
tags: [genui, a2ui, a2ui_flutter, catalog, widgets, json-schema]
status: verified
updated: 2026-12-04
sources: [https://pub.dev/packages/a2ui_flutter/versions/0.6.0, https://pub.dev/packages/a2ui_core/versions/0.10.0, https://github.com/a2ui-project/a2ui/blob/main/.agents/skills/a2ui-migration/references/dart_genui_to_1_0.md]
links: [genui-catalog-ids, genui-prompt-builder, genui-data-model, genui-user-actions, genui-test-catalog-items, ux-genui-catalog-as-ds, genui-migration-to-a2ui-packages]
---
# Un composant = nom + schéma JSON + `builder`

L'agent ne peut produire que des composants déclarés dans le catalogue. Un `ComponentImplementation` (`a2ui_flutter`) se compose d'un `name` (la valeur de `"component"`), d'un `schema` (`json_schema_builder`) et d'un `builder` qui reçoit les props déjà résolues.

```dart
final riddleCard = ComponentImplementation(
  name: 'RiddleCard',
  schema: Schema.object(properties: {
    'question': CommonSchemas.dynamicString, // v1.0 : CommonSchemasV1.dynamicString
    'answer': CommonSchemas.dynamicString,
  }, required: ['question', 'answer']),
  builder: (context, node, props, buildChild) => RiddleCard(
    question: props.string('question') ?? '', answer: props.string('answer') ?? ''),
);
final catalog = v0_9.basicCatalog().derive(catalogId: myId, addComponents: [riddleCard]);
```

- `props` : `string`, `number`, `boolean`, `list`, `value` (null si absent ou d'un autre type), `writable(key)` pour écrire, `action(key)`, `child(key)` / `children(key)` + `buildChild(node)` pour les enfants.
- `node` : `componentId`, `instanceId` (unique par position, à utiliser pour les clés), `type`, `context` (`dataContext`, `dispatchAction`).
- `A2uiSurface.of(context)` : `id`, `theme`, `dataModel`, `componentsModel`, `dispatchError`.
- Schémas liables : `CommonSchemas.dynamicString/Number/Boolean/StringList/Value`, `dataBinding`, `functionCall`, `componentId`, `childList`, `action`, `checkRule` (v0.9).
- `ComponentImplementation(allowedParents:, allowedChildren:)` restreint l'emplacement ; une violation est refusée (`UNALLOWED_PARENT`, `UNALLOWED_CHILD`).
- Les descriptions du schéma vont dans le prompt de l'agent : les écrire pour le modèle (le quoi et le quand).

⚠️ Pièges
- **Le schéma est utilisé tel quel** : plus d'ajout automatique de `component` ni d'`additionalProperties: true`. Un `additionalProperties: false` écrit est appliqué ; en `ValidationConfig.strict`, une propriété non déclarée est refusée.
- **Lier un objet entier** (`data: {"path": "/kpi"}`) : déclarer `data` comme un objet qui a une propriété `path` ; le binder en fait une liaison (`_isDynamicBranch`, `lib/src/resolution/generic_binder.dart` d'`a2ui_core` 0.10.0) et `props.value('data')` rend l'objet du data model. Écrire le builder pour trois états : `null`, objet incomplet (état neutre), objet complet.
- Union littéral / liaison : l'écrire en `anyOf`. Un `oneOf` dont la branche littérale est un objet sans clé requise refuse `{"path": ...}` (deux branches valides) et fait rejeter tout l'`updateComponents`.
- Un enfant déclaré `Schema.string()` n'est pas résolu en nœud : utiliser `CommonSchemas.componentId`.
- Une exception dans le `builder` n'est pas attrapée : erreur de build, l'agent n'est pas prévenu.
- Avant que le `root` arrive, la surface ne rend rien : peindre un squelette **autour** d'`A2uiSurface` à partir de l'état de l'app.
- Déclarer `json_schema_builder` en dépendance directe, importé avec `hide ValidationResult` (conflit avec `a2ui_core`) ; `hide Action` si `Action` de Flutter est utilisé dans le fichier.
- Préférer des widgets métier de haut niveau aux primitives : moins de tokens, rendu plus fiable (opinion).

## `genui` 0.10.4 (historique jusqu'à la migration du code)
- `CatalogItem(name, dataSchema, widgetBuilder: (CatalogItemContext) …, exampleData)` ; valeurs liées par `BoundString`/`BoundObject` ; `dataSchema` ajoutait `component` et `additionalProperties: true`.
- Une exception du `widgetBuilder` affichait `FallbackWidget` et partait au LLM (`INTERNAL_ERROR`) ; `exampleData` servait à `DebugCatalogView` (sans équivalent).

---
id: genui-test-catalog-items
title: Tester un composant de catalogue (ComponentImplementation) dans une surface
tags: [genui, a2ui, a2ui_flutter, testing, widget-test, catalog]
status: verified
updated: 2026-12-04
sources: [https://github.com/a2ui-project/a2ui/blob/main/.agents/skills/a2ui-migration/references/dart_genui_to_1_0.md, https://pub.dev/packages/a2ui_flutter/versions/0.6.0, https://pub.dev/packages/a2ui_core/versions/0.10.0, https://pub.dev/packages/a2ui_agent/versions/0.6.0]
links: [genui-custom-catalog-item, genui-test-surface-controller, genui-catalog-ids, genui-migration-to-a2ui-packages, test-pyramid-flutter, test-golden-alchemist]
---
# Un composant se teste sans LLM : catalogue dérivé, `MessageProcessor` strict, `A2uiSurface`

`catalog.buildWidget(CatalogItemContext(...))` n'existe plus : le `builder` reçoit un nœud résolu et des `ComponentProps`, que seule une surface fournit simplement. Recette (m) du guide de migration (`rating` : composant de sa recette (h)) :

```dart
CatalogImplementation _catalog() => v0_9.basicCatalog().derive(
    catalogId: 'https://example.com/test/catalog.json',
    components: ['Column', 'Text'],     // composants de base utilisés par le test
    addComponents: [rating]);
testWidgets('Rating écrit la valeur et envoie l’action', (tester) async {
  final h = await pumpA2ui(tester, [    // harnais de genui-test-surface-controller
    {'version': 'v0.9', 'updateDataModel': {'surfaceId': 'main', 'path': '/', 'value': {'stars': 2}}},
    {'version': 'v0.9', 'updateComponents': {'surfaceId': 'main', 'components': [
      {'id': 'root', 'component': 'Rating', 'label': 'Étoiles', 'value': {'path': '/stars'},
       'onChanged': {'event': {'name': 'rated', 'context': {'stars': {'path': '/stars'}}}}},
    ]}},
  ]);
  await tester.tap(find.byTooltip('4'));
  await tester.pump();
  expect(h.processor.model.getSurface('main')!.dataModel.get('/stars'), 4);
  expect(h.actions.single.context, {'stars': 4});
  expect(h.errors, isEmpty);
});
```

- **Valider les exemples contre le schéma :** `validateCatalogItemExamples` et `exampleData` n'ont pas d'équivalent. Passer chaque exemple JSON dans un `MessageProcessor` en `ValidationConfig.strict` et vérifier qu'aucune erreur ne sort (guide). Hors Flutter, `validatePayload(catalogs, messages)` d'`a2ui_agent` fait ce contrôle côté agent.
- **Contrôle visuel :** `DebugCatalogView` n'a pas d'équivalent. Le guide renvoie à l'app de galerie `a2ui_explorer` du dépôt, ou à un écran de test qui rend les exemples avec `A2uiSurface` (goldens possibles).
- Appeler le `builder` sans `A2uiSurface` reste possible (`SurfaceModel` + `NodeResolver`, guide), seulement pour un composant qui n'appelle pas `A2uiSurface.of(context)`.
- Pour du BDD, encapsuler `pumpA2ui(tester, messages)` dans une étape réutilisable (opinion).

⚠️ Pièges
- Fixtures reprises des exemples `genui` : clés refusées en strict. `Button` `"primary": true` → `"variant": "primary"` ; `DateTimeInput` `"variant": "date"` → `"enableDate": true` ; `Tabs` `label`/`content` → `title`/`child`, sans `activeTab` (guide).
- En strict, une propriété non déclarée est refusée, sauf `additionalProperties: true` dans le schéma ([genui-custom-catalog-item]).
- Images réseau : les tests du paquet remplacent `HttpClient` par un faux serveur d'images (`test/support/image_server.dart`, non publié) ; en prévoir un.

## `genui` 0.10.4 (historique jusqu'à la migration du code)
- `catalog.buildWidget(CatalogItemContext(id:, type:, data:, buildChild:, dispatchEvent:, …))` dans un `Builder`.
- `validateCatalogItemExamples(item, catalog)` exporté par `package:genui/test.dart` ; `DebugCatalogView` affichait les `exampleData`.

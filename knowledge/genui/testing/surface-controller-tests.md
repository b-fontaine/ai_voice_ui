---
id: genui-test-surface-controller
title: Tester le rendu de bout en bout — MessageProcessor + A2uiSurface, sans LLM
tags: [genui, a2ui, a2ui_core, a2ui_flutter, testing, widget-test]
status: verified
updated: 2026-12-04
sources: [https://github.com/a2ui-project/a2ui/blob/main/.agents/skills/a2ui-migration/references/dart_genui_to_1_0.md, https://pub.dev/packages/a2ui_flutter/versions/0.6.0, https://pub.dev/packages/a2ui_core/versions/0.10.0]
links: [genui-test-catalog-items, genui-architecture, genui-a2ui-messages, genui-custom-llm-adapter, genui-user-actions, genui-error-reporting, genui-migration-to-a2ui-packages, test-mock-boundaries-only]
---
# On injecte du JSON A2UI scripté dans un `MessageProcessor`, puis on pompe `A2uiSurface`

Patron de la recette (m) du guide de migration et des tests d'`a2ui_flutter` 0.6.0. Leur harnais (`test/support/surface_harness.dart`) n'est **pas publié** dans `lib/` : chaque projet écrit le sien, en quelques lignes.

```dart
final catalog = v0_9.basicCatalog();   // package:a2ui_flutter/v0_9/basic_catalog.dart
final processor = MessageProcessor<ComponentImplementation>(
    catalogs: [catalog], validationConfig: ValidationConfig.strict);  // strict en test
addTearDown(processor.dispose);
final actions = <A2uiRendererAction>[], errors = <A2uiRendererError>[];
processor.model.onAction.subscribe(actions.add);
processor.model.onError.subscribe(errors.add);
processor.processMessages([
  {'version': 'v0.9', 'createSurface': {'surfaceId': 'main', 'catalogId': catalog.id}},
  {'version': 'v0.9', 'updateComponents': {'surfaceId': 'main', 'components': [
    {'id': 'root', 'component': 'Button', 'child': 't', 'action': {'event': {'name': 'ok'}}},
    {'id': 't', 'component': 'Text', 'text': 'Valider'},
  ]}},
]);
await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(
    child: A2uiSurface(surface: processor.model.getSurface('main')!)))));
expect(find.text('Valider'), findsOneWidget);
await tester.tap(find.text('Valider'));
await tester.pump();
expect(actions.single.name, 'ok');
expect(errors, isEmpty);
```

Niveaux de test recommandés (opinion) :
1. **Composant :** voir [genui-test-catalog-items].
2. **Rendu de surface :** fixtures JSONL réelles (enregistrées depuis le backend ou le modèle) rejouées par `processMessages` ; données lues par `surface.dataModel.get('/chemin')`.
3. **Session :** faux client injecté, qui renvoie des fragments scriptés, pour tester l'enchaînement des tours, les erreurs et le Bloc hôte sans réseau (l'exemple `example_v0_9` d'`a2ui_flutter` a un `FakeClient implements LlmClient`).
4. **Évaluation du modèle** (hors CI) : vérifier que le prompt produit des messages valides pour un panel d'intentions.

⚠️ Pièges (guide, § Tests)
- `ValidationConfig.strict` exige un composant `root`, des références résolues et tout composant atteignable : renommer la racine des fixtures.
- Une fixture invalide est **rejetée entière** (`VALIDATION_FAILED`) et la surface ne change pas : séparer le cas « valide mais inhabituel » du cas refusé, et vérifier le contenu rendu.
- `getSurface(id)` est `null` tant que le `createSurface` n'est pas traité : un test qui espace ses messages avance le temps avant de pomper `A2uiSurface`.
- Fixtures aux propriétés imbriquées sous `"properties"`, ou `components: []` : refusées ([genui-migration-to-a2ui-packages]).
- Monter sous `MaterialApp` + `Scaffold` : les composants d'entrée de base exigent un ancêtre `Material`.

## `genui` 0.10.4 (historique jusqu'à la migration du code)
- `SurfaceController.handleMessage(CreateSurfaceMessage(...))`, puis `Surface(surfaceContext: controller.contextFor(id))` ; action lue sur `controller.onSubmit` (`UiInteractionPart`).
- Validation asynchrone après application : une fixture invalide passait quand même.

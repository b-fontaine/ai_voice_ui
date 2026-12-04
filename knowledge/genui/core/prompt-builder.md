---
id: genui-prompt-builder
title: Prompt système A2UI généré depuis le catalogue (a2ui_agent, promptSnippet)
tags: [genui, a2ui, a2ui_agent, prompt, llm, tokens]
status: verified
updated: 2026-12-04
sources: [https://pub.dev/packages/a2ui_agent/versions/0.6.0, https://github.com/a2ui-project/a2ui/blob/main/.agents/skills/a2ui-migration/references/dart_genui_to_1_0.md]
links: [genui-architecture, genui-custom-llm-adapter, genui-custom-catalog-item, genui-multiple-surfaces, genui-migration-to-a2ui-packages, genui-voice-bridge]
---
# Le prompt système porte le format de réponse, le catalogue et les exemples : `promptSnippet`

Un modèle n'écrit de l'A2UI valide que si son prompt système décrit le format de réponse, les composants et fonctions du catalogue, et des exemples. Dans `a2ui_agent` 0.6.0, `A2uiRequestProcessor.promptSnippet` génère ce bloc ; l'app place son rôle et ses consignes autour.

```dart
final agent = A2uiGenerator(
  catalogs: [CatalogConfig(catalog,
      transformers: [ComponentPruningTransformer(['Column', 'Text', 'RiddleCard'])])],
  examples: [exampleTurn],                       // tours few-shot, validés contre le catalogue
  inferenceFormatFactory: const DirectJsonFormatFactory(
    allowedMessages: ['createSurface', 'updateComponents']), // ex-SurfaceOperations.createOnly
).createProcessor(A2uiRendererCapabilities.forCatalogIds([catalog.id])); // v0.9 par défaut
final systemPrompt = '$appInstructions\n${agent.promptSnippet}';
```

- **Négociation :** `createProcessor(capabilities)` garde les catalogues que le rendu déclare, dans la version la plus récente qu'ils ont en commun ; les capacités sont obligatoires.
- **Formats :** Express (notation compacte, par défaut, blocs `<a2ui>`) ou direct JSON (`DirectJsonFormatFactory`, tableau JSON entre balises `<a2ui-json>`). La réponse se lit avec le parseur du **même** processeur ([genui-custom-llm-adapter]).
- `allowedMessages` limite les types de messages décrits au modèle. Chat (chaque tour crée) ou canvas (les tours mettent à jour) se règle aussi par le `RendererState` passé au parseur.
- `CatalogConfig(transformers:)` : `ComponentPruningTransformer` et `FunctionPruningTransformer` restreignent le catalogue, donc le prompt.
- Les `instructions` du catalogue et les descriptions des schémas entrent dans le prompt : les écrire pour le modèle ([genui-custom-catalog-item]).
- `SkillGenerator` (0.6.0) produit aussi des paquets `SKILL.md` à partir du format et des catalogues.

**Taille mesurée le 2026-12-04** (`a2ui_agent` 0.6.0, catalogue de base seul, sans exemple) : Express 20 613 caractères en v0.9 et 23 514 en v1.0 ; direct JSON 40 638 en v0.9 et 43 982 en v1.0. Limiter `allowedMessages` à `createSurface` + `updateComponents` ne retire que 4 à 8 %. À 4 caractères par token (estimation), cela fait 5 000 à 11 000 tokens.

⚠️ Pièges
- Le catalogue de base v0.9 n'a pas d'`instructions` : les règles que `genui` ajoutait au prompt disparaissent. Écrire celles de l'app si l'agent en a besoin (guide de migration).
- Des consignes de format écrites à la main (« JSON entre balises Markdown », « un objet par ligne ») contredisent `<a2ui-json>` : les retirer. Une option qui impose une réponse JSON unique (`response_format: json_object`) ne laisse pas de place aux balises.
- Le prompt `genui` en mode chat interdisait de modifier les surfaces des tours précédents : garder cette phrase dans l'app si elle s'applique encore (guide).
- Un tour de modèle vocal temps réel ne doit pas porter ce bloc, trop long (opinion, [genui-voice-bridge]).
- Un widget du catalogue n'est employé de façon fiable que si le prompt ou un exemple le montre (opinion).

## `genui` 0.10.4 (historique jusqu'à la migration du code)
- `PromptBuilder.chat(catalog:, systemPromptFragments:)` (`SurfaceOperations.createOnly`) ou `PromptBuilder.custom(allowedOperations:)`, puis `systemPromptJoined()`.
- Fragments statiques (`currentDate()`, `acknowledgeUser()`…) : sans équivalent, recopier les chaînes. Coût annoncé par la doc `genui` : 3 000 à 5 000+ tokens.
- Correspondances : [genui-migration-to-a2ui-packages].

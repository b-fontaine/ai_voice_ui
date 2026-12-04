---
id: ds-widgetbook-4-genui
title: Widgetbook 4.0 bêta — cataloguer et tester un catalogue GenUI
tags: [widgetbook, genui, a2ui, a2ui_flutter, catalog, testing, design-system]
status: verified
updated: 2026-12-04
sources: [https://docs.widgetbook.io/~v4/genui/overview, https://docs.widgetbook.io/~v4/genui/catalog, https://docs.widgetbook.io/~v4/genui/testing, https://github.com/widgetbook/widgetbook/blob/v4/docs/genui/overview.mdx, https://pub.dev/packages/a2ui_flutter/versions/0.6.0, https://pub.dev/packages/a2ui_core/versions/0.10.0, https://pub.dev/api/packages/genui]
links: [ux-genui-catalog-as-ds, genui-migration-to-a2ui-packages, genui-custom-catalog-item, genui-test-catalog-items, genui-test-surface-controller, ds-widgetbook-4-testing, adr-0008-ds-widgetbook-4-beta]
---
# Widgetbook v4 documente le catalogue GenUI, sans API spécifique

La doc v4 a une section GenUI (overview, catalog, testing ; ajoutée le 2026-08-08, PR #2006). Elle le dit : « Widgetbook has no GenUI-specific API ». Tout repose sur les stories, args, scénarios et modes habituels. Relue le 2026-12-04.

## Correspondance (doc Widgetbook, puis équivalent `a2ui_flutter`)
Les exemples de la doc utilisent encore l'API de `genui` (`CatalogItem`, `BoundString`, `context.dataContext`), paquet arrêté sur pub.dev ; équivalents : [[genui-migration-to-a2ui-packages]].

| Doc Widgetbook (`genui`) | `a2ui_flutter` 0.6.0 | Widgetbook v4 |
|---|---|---|
| `CatalogItem.name` | `ComponentImplementation.name` | Component de l'arbre |
| `dataSchema` | `schema` | Args typés |
| `widgetBuilder` | `builder(context, node, props, buildChild)` | widget rendu par la story |
| `A2uiMessage` (payload en cache) | JSON décodé passé à `MessageProcessor.processMessages` | `Arg.fixed`, un `_Scenario` par payload |

## Recommandations de la doc
- **Règles du catalogue :** widgets petits et composables ; sensibles au thème (le modèle fournit des données, jamais de style) ; données en entrée, sélections écrites dans le `DataModel` de la surface, sans navigation ni appel d'API ; complets à toute entrée permise par le schéma.
- **Séparer** le widget présentationnel du binding de catalogue ; un **widget hôte stateful** remplace le `DataModel` dans la story. Les callbacks ne sont ni des args ni des propriétés de schéma.
- **Scénarios aux bords du schéma :** chaîne la plus longue, liste min et max, chaque valeur d'enum, optionnel présent et absent ; un scénario « Selects a tile » teste le binding via `run`.
- **Locale et taille de texte :** croiser chaque scénario avec une `ScenarioDefinition` globale (`TextScaleMode(2.0)`).
- **Surfaces A2UI en cache :** rejouer des payloads réels (y compris ceux qui ont cassé) dans un widget `CachedSurface`, un `_Scenario` par payload.
- Violations a11y dans `build/.widgetbook/<Component>/<Story>/<Scenario>.json`, jamais en échec du test ; diff des snapshots réservé à Widgetbook Cloud.

## `CachedSurface` avec `a2ui_*` (esquisse, opinion)
Hôte stateful : `initState` crée `MessageProcessor<ComponentImplementation>(catalogs: [catalogue de l'app])` et appelle `processMessages(payload)` ; `build` rend `A2uiSurface(surface: processor.model.getSurface(surfaceId)!)` sous un ancêtre `Material` ; `dispose` appelle `processor.dispose()`. Même patron que le test de rendu [[genui-test-surface-controller]]. Le payload reste du JSON versionné (fixture) : pas de réseau ni de LLM dans le catalogue.

## Usage recommandé (opinion)
- Le catalogue GenUI **est** le design system ([[ux-genui-catalog-as-ds]]) : une story par composant du catalogue, args alignés sur le `schema`.
- Sans Cloud ([[adr-0006-ds-no-widgetbook-cloud]]) : les violations a11y du JSON servent de gate maison, les goldens restent dans alchemist ([[ds-widgetbook-4-testing]]).
- Tests unitaires des composants (schéma, props) dans la suite A2UI ([[genui-test-catalog-items]]) ; Widgetbook couvre le rendu.

## ⚠️ Pièges
- `CachedSurface` est un widget **d'exemple** de la doc, à écrire soi-même.
- Un payload invalide est rejeté entier par `MessageProcessor` et la surface ne rend rien : capturer les erreurs sur `processor.model.onError` dans le scénario ([[genui-migration-to-a2ui-packages]]).
- Une fixture enregistrée avec `genui` qui contient `components: []` est refusée par `a2ui_core` : corriger les payloads en cache avant de les rejouer.

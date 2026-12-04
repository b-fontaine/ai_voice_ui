---
id: ux-genui-catalog-as-ds
title: Le catalogue A2UI est le reflet du design system
tags: [genui, a2ui, a2ui_flutter, catalog, design-system, theming]
status: verified
updated: 2026-12-04
sources: [https://a2ui.org/concepts/catalogs/, https://pub.dev/packages/a2ui_flutter/versions/0.6.0, https://pub.dev/packages/a2ui_core/versions/0.10.0, https://pub.dev/api/packages/genui, https://a2ui.org/guides/theming/, https://a2ui.org/specification/v0.9.1-a2ui/, https://docs.flutter.dev/ai/genui/get-started, https://docs.flutter.dev/ai/genui/components]
links: [genui-custom-catalog-item, genui-migration-to-a2ui-packages, genui-catalog-ids, ds-component-api, ds-widgetbook-4-genui, ds-governance-versioning]
---
# En production, le catalogue A2UI reflète directement le design system

a2ui.org recommande qu'une app de production définisse **son propre catalogue**, qui reflète son design system, plutôt que d'adapter le Basic Catalog au DS. On peut toutefois importer certaines définitions du Basic Catalog dans son catalogue.

- **Flutter (`a2ui_flutter` 0.6.0) :** `v0_9.basicCatalog()` sert à démarrer ; `derive(...)` lui ajoute ses composants. En production, un catalogue sur mesure. API d'un composant (`ComponentImplementation`) : [[genui-custom-catalog-item]]. `genui` est arrêté ; la doc Flutter (docs.flutter.dev/ai/genui) décrit encore ses `CatalogItem` : correspondances dans [[genui-migration-to-a2ui-packages]].
- **Thème :** le style des surfaces est contrôlé par le renderer, et le thème relève de l'implémentation du catalogue. L'agent n'envoie que des **indications sémantiques**, jamais de styles visuels.
- **Nom de l'indication :** le guide de theming dit encore `usageHint` (terme v0.8). En v0.9.1, le composant `Text` porte `variant` (`h2`, `caption`…). Le principe reste le même.
- **Builders :** le `builder(context, node, props, buildChild)` d'un `ComponentImplementation` lit le thème Flutter par `Theme.of(context)`. Le `theme` envoyé par l'agent dans `createSurface` (v0.9 seulement, retiré en v1.0) est exposé tel quel en `Map` par `A2uiSurface.of(context).theme` (`SurfaceModel.theme`, `a2ui_core` 0.10.0) ; aucune autre API de thème.
- **Négociation :** le client envoie `supportedCatalogIds` ; l'agent fige un catalogue pour la vie de la surface ([[genui-catalog-ids]]).

Seules les lignes Flutter ci-dessus sont relues le 2026-12-04 (code des paquets) ; les règles a2ui.org sont un relevé du 2026-10-27, non vérifié le 2026-12-04.

## Versionner le catalogue comme une API
- Ajouter un composant est sans risque.
- On ne supprime pas : `deprecated: true` + `x-deprecated-reason`, et le renderer garde le support.
- Un changement cassant donne une **version majeure dans l'URI du `catalogId`** (v1 → v2). Pendant la migration, le client annonce v1 et v2.

## Règles recommandées (opinion)
- Chaque `ComponentImplementation` **enveloppe un composant `Ds*`** du design system : il ne crée pas de style, il lit `ThemeData` et les `ThemeExtension` du DS via le `context` du builder.
- Un item = une story Widgetbook v4 (`Meta(DsX.new)`), plus une surface A2UI en cache rejouée via `CachedSurface` ([[ds-widgetbook-4-genui]]).
- Les `variant` exposés au LLM correspondent aux variantes nommées du composant DS ([[ds-component-api]]).
- Rédiger les `description` du schéma pour le LLM (quoi, quand). Que le LLM les lise est une **inférence** : le schéma est injecté dans le prompt, la doc ne le dit pas explicitement.
- Le catalogue suit le même rythme de versionnage que le package DS ([[ds-governance-versioning]]).

## ⚠️ Pièges
- Les composants du Basic Catalog **ignorent le `theme`** envoyé par l'agent dans `createSurface` : ne pas compter dessus pour habiller l'UI.
- Ne pas styler l'UI à partir du `theme` de la surface : il disparaît en v1.0 ; le thème reste celui du DS côté renderer.
- `a2ui_core` 0.10.0 lit A2UI v0.9 et v1.0 ; la doc Flutter garde des noms v0.8 (relevé du 2026-10-27) : se fier à la spec et au code du paquet.

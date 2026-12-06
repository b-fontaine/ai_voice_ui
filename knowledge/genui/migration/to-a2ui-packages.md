---
id: genui-migration-to-a2ui-packages
title: Migrer de genui 0.10 vers a2ui_core / a2ui_flutter — correspondances et pièges
tags: [genui, a2ui, a2ui_core, a2ui_flutter, migration, versions]
status: verified
updated: 2026-12-06
sources: [https://github.com/a2ui-project/a2ui/blob/main/.agents/skills/a2ui-migration/references/dart_genui_to_1_0.md, https://pub.dev/packages/a2ui_core/versions/0.10.0, https://pub.dev/packages/a2ui_flutter/versions/0.6.0, https://pub.dev/api/packages/genui, https://github.com/a2ui-project/a2ui/blob/main/specification/v0_9/json/server_to_client.json]
links: [genui-overview, genui-architecture, genui-a2ui-v09-to-v10, genui-migration-0-10, genui-catalog-ids, genui-custom-catalog-item, genui-data-model, genui-error-reporting, genui-multiple-surfaces]
---
# `genui` 0.10 → `a2ui_core` + `a2ui_flutter` : même fil A2UI v0.9, autre moteur

Guide officiel : `dart_genui_to_1_0.md` du dépôt `a2ui-project/a2ui` (skill `a2ui-migration`), écrit contre `a2ui_core` 0.6.0 / `a2ui_flutter` 0.2.0 ; les points ci-dessous sont revérifiés dans le code d'`a2ui_core` 0.10.0 et d'`a2ui_flutter` 0.6.0 (2026-12-04).

| `genui` 0.10.x | `a2ui_*` |
|---|---|
| `SurfaceController`, `handleMessage` | `MessageProcessor<ComponentImplementation>`, `processMessages` / `processMessagesWithErrors` |
| `A2uiMessage.fromJson` | `AgentToRendererMessage.fromJson` (souvent inutile : `processMessages` prend le JSON décodé) |
| `Surface`, `contextFor(id)` | `A2uiSurface(surface:)`, `processor.model.getSurface(id)` |
| `surfaceUpdates`, `onSubmit` | `model.onSurfaceCreated` / `onSurfaceDeleted`, `model.onAction`, `model.onError` |
| `CatalogItem`, `Catalog`, `copyWith(newItems:)` | `ComponentImplementation`, `CatalogImplementation`, `v0_9.basicCatalog().derive(...)` |
| `CatalogItemContext`, `BoundString`, `BoundObject` | `builder(context, node, props, buildChild)`, `ComponentProps` (`props.string`, `props.value`) |
| `A2uiSchemas.*` | `CommonSchemas.*` (v0.9), `CommonSchemasV1.*` (v1.0) |
| `ActionDelegate`, `Conversation`, `A2uiTransportAdapter`, `PromptBuilder` | aucun dans le moteur ; prompt et analyse d'un modèle : `a2ui_agent` |

Imports v0.9 : `package:a2ui_core/a2ui_core.dart`, `package:a2ui_flutter/a2ui_flutter.dart`, `package:a2ui_flutter/v0_9/basic_catalog.dart` (`as v0_9`), `CommonSchemas`. v1.0 : `package:a2ui_flutter/basic_catalog.dart`, `CommonSchemasV1`. Conseil du guide : **garder v0.9 tant que l'agent ne change pas** dans la même étape ; passer à v1.0 avec l'agent.

## Changements de comportement (détails dans les notes liées)
- Validation synchrone avant application ; un message invalide est rejeté entier ([genui-error-reporting]).
- Second `createSurface`, ou update d'une surface inconnue → `INTEGRITY_ERROR`, plus de tampon ([genui-multiple-surfaces]).
- Composant absent, inconnu ou cyclique : rien n'est rendu ; erreurs sur les écouteurs d'erreur de la surface (`a2ui_flutter` 0.1.0).
- Schéma pris tel quel, `additionalProperties: false` appliqué ([genui-custom-catalog-item]).
- `a2ui_flutter` ne ré-exporte pas `a2ui_core` (`lib/a2ui_flutter.dart`) : un paquet qui l'importe le déclare ; dans un workspace pub, tous les membres montent ensemble.
- Markdown et `openUrl` ne sont plus intégrés (`A2uiMarkdown`, `basicCatalog(openUrl:)`) ; `a2ui_flutter` 0.6.0 ne tire plus `audioplayers` ni `url_launcher` (API pub.dev).
- Arguments renommés : `formatNumber(decimals, grouping)`, `formatCurrency(currency, …)`, `formatDate(format)`.
- Rendu : `Column` s'étire par défaut, `Row`/`Column` deviennent des `Flex`, tailles d'`Image` changées : prévoir des écarts de goldens (guide).

## Quatre pièges hors guide, revérifiés le 2026-12-04
1. **Version stricte dans un décodeur maison.** `A2uiProtocolVersion` accepte `"v0.9"`, `"v0.9.1"` et `"1.0"` (`lib/src/primitives/protocol_version.dart`) et `fromJson` lit les trois : une app qui doit rester sur v0.9 exactement vérifie `version` **avant** `fromJson` / `processMessages`.
2. **Propriété `data` traitée comme liaison.** Toute branche de schéma d'objet qui déclare `path` (sans `componentId`) est une liaison (`_isDynamicBranch`, `lib/src/resolution/generic_binder.dart`) : `props.value('data')` rend l'objet du data model, le schéma reste `{path}`.
3. **`DataModel.set` copie.** La valeur est copiée en profondeur (`_own`, `lib/src/core/data_model.dart`) : un test qui reproduisait la modification en place du message par `genui` doit changer ; redécoder depuis le brut reste sûr.
4. **`components: []` refusé.** `AgentToRendererMessage.fromJson` lève « must hold at least one component » (`_components`, `lib/src/core/messages.dart`), conforme au `minItems: 1` du schéma `server_to_client.json` v0.9 : corriger les fixtures.

⚠️ Pièges
- Lignes du guide dépassées en 0.10.0 : `metadata` d'un composant v0.9 est une propriété ordinaire depuis `a2ui_core` 0.7.0 ; `processor.addCatalog` existe depuis 0.9.0.
- `AgentToRendererMessage.fromJson` refuse tout champ inconnu (`_checkKeys`, `lib/src/core/messages.dart`) : un message à champ en trop est rejeté, pas ignoré.
- Conflits d'import : `json_schema_builder` avec `hide ValidationResult` ; `hide Action` sur `a2ui_core` si `Action` de Flutter sert dans le fichier.

## Constaté pendant une migration réelle (2026-12-04, `a2ui_core` 0.10.0 / `a2ui_flutter` 0.6.0)
- **Copie défensive inutile.** `fromJson` accepte une `Map` non modifiable, et le moteur ne modifie jamais un message décodé. On peut donc décoder tel quel un brut gelé (journal de rejeu). Ce n'était pas le cas avec `genui`, qui modifiait en place.
- **`MessageProcessor.dispose()` existe.** Il libère le modèle puis le RPC : on l'appelle plutôt que `model.dispose()` seul.
- **`ValidationConfig.strict` exige un `root` et refuse les orphelins** (`checkComponentsUpdate`, `component_model.dart` ; `checkComponentGraph`, `component_graph.dart`). Le contrôle porte sur le modèle **après fusion du lot** avec les composants déjà présents : un lot sans `root` passe si `root` existe déjà, et échoue sinon (« Missing root component »). Un composant non atteignable depuis `root` est refusé (« Component '<id>' is not reachable from 'root' », `allowOrphanComponents: false`). Un validateur métier qui veut un graphe complet à chaque message doit donc l'exiger lui-même : le moteur ne le fait pas. Avec des `updateComponents` complets, `strict` convient aussi en production.
- **`A2uiSurface` rend `SizedBox.shrink`** tant que la racine n'est pas arrivée. Un squelette ou un état d'attente reste donc à la charge de l'app.
- **Remise à vide, puis recréation d'une surface de même id.** Le second `createSurface` donne `INTEGRITY_ERROR` si un message encore en attente passe après la suppression. La remise à vide doit circuler **dans le même flux ordonné** que les messages, et non par un autre canal concurrent.

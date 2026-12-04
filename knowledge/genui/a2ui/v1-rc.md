---
id: genui-a2ui-v1-rc
title: A2UI v1.0 — changements majeurs par rapport à v0.9
tags: [a2ui, protocol, versions, migration]
status: verified
updated: 2026-12-04
sources: [https://a2ui.org/specification/v1.0-evolution-guide/, https://github.com/a2ui-project/a2ui/blob/main/specification/v1_0/docs/evolution_guide.md, https://a2ui.org/specification/v1.0-a2ui/, https://github.com/a2ui-project/a2ui/tree/main/specification/v1_0/json, https://a2ui.org/specification/versions.json]
links: [genui-a2ui-v09-to-v10, genui-a2ui-overview, genui-a2ui-messages, genui-a2ui-client-messages, genui-catalog-ids, genui-data-model, genui-migration-to-a2ui-packages]
---
# A2UI v1.0, version courante, casse le format des liaisons et ajoute le RPC bidirectionnel

v1.0 est la version `current` de `versions.json` (relu le 2026-12-04) ; v0.9 et v0.9.1 sont `previous`. Changements (guide d'évolution v0.9 → v1.0, relu le 2026-12-04) :
- **Préfixe `@` réservé :** `@path` (liaison), `@call` (appel de fonction), `@index` (index d'itération dans un template). Clés d'enveloppe de composant : `@accessibility`, `@checks`, `@metadata`, `@catalogId`. Un objet `{"path": ...}` sans `@` devient un **littéral**. Réécriture pas à pas : [genui-a2ui-v09-to-v10].
- **Version sur le fil :** `"version": "1.0"` partout (agent → renderer, renderer → agent, data model).
- **RPC bidirectionnel :** `callRendererFunction` / `rendererFunctionResponse` (agent → renderer) et `callAgentFunction` / `agentFunctionResponse` (renderer → agent). Le catalogue déclare `allowedCallers` (`rendererOnly` par défaut, `agentOnly`, `rendererOrAgent`) et `requiresUserActivation`.
- **Catalogues mélangeables** dans une surface : `@catalogId` par composant, `catalogId` par appel de fonction ; `createSurface.catalogId` devient facultatif et sert de défaut. Sans l'un ni l'autre, le composant n'est pas rendu (pas de repli sur les capacités). Tous les catalogues d'une surface visent la même version.
- **`createSurface`** peut porter `components`, `dataModel` et `metadata` : une UI complète en un message. Il perd `theme` ; le catalogue perd `$defs/theme` et `primaryColor`.
- **`updateDataModel.value` obligatoire** : `null` explicite supprime la clé (en v0.9, l'omettre supprimait).
- Renommage **client/serveur → renderer/agent** : `agent_to_renderer.json`, `renderer_to_agent.json`, `renderer_capabilities.json`, métadonnées `a2uiRendererCapabilities` / `a2uiRendererDataModel`.
- Catalogue : `protocolVersion` (absent = `"0.9"`), `instructions` (remplace `rules.txt`), `functions` en objet, contraintes `allowedParents` / `allowedChildren` (`Surface` réservé), noms conformes à UAX #31.
- `Action.event.userMessage` : texte résolu par le renderer, joint à l'`action` sortante.
- Accessibilité : `live` (ARIA) et `hidden` ajoutés à `@accessibility`.
- Catalogue de base : `Text.variant` réduit à `caption` et `body` (titres en Markdown `#`…`#####`), `TextField.value` obligatoire, `validationRegexp` remplacé par `@checks` + `regex`, `openUrl` avec `requiresUserActivation: true`. Id : `https://a2ui.org/specification/v1_0/catalogs/basic/catalog.json`.
- Type MIME : `application/a2ui+json` (déjà celui de l'extension A2A en v0.9).

⚠️ Pièges
- **Ne pas migrer par rechercher/remplacer** `"path"` → `"@path"` : les templates de `ChildList` (`{"componentId", "path"}`) et le `path` de `updateDataModel` gardent leur forme ([genui-a2ui-v09-to-v10]).
- Un catalogue écrit pour v0.9 ne sert pas tel quel à un moteur v1.0 : il est reconstruit avec `"protocolVersion": "1.0"`.
- Moteur Flutter : `a2ui_core` 0.10.0 / `a2ui_flutter` 0.6.0 implémentent v1.0 (catalogue `package:a2ui_flutter/basic_catalog.dart`, `CommonSchemasV1`) ; `genui` 0.10.x, arrêté, n'implémente que v0.9 ([genui-migration-to-a2ui-packages]).
- L'id `genui-a2ui-v1-rc` vient du relevé du 2026-10-26 (v1.0 alors en préversion) ; il est gardé pour les renvois.

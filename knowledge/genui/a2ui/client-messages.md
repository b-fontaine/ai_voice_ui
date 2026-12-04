---
id: genui-a2ui-client-messages
title: A2UI — messages renderer → agent (action, error, capacités), v0.9 et v1.0
tags: [a2ui, protocol, events, capabilities]
status: verified
updated: 2026-12-04
sources: [https://github.com/a2ui-project/a2ui/blob/main/specification/v0_9/json/client_to_server.json, https://github.com/a2ui-project/a2ui/blob/main/specification/v0_9/json/client_capabilities.json, https://github.com/a2ui-project/a2ui/blob/main/specification/v0_9/docs/a2ui_extension_specification.md, https://github.com/a2ui-project/a2ui/blob/main/specification/v1_0/json/renderer_to_agent.json, https://github.com/a2ui-project/a2ui/blob/main/specification/v1_0/json/renderer_capabilities.json, https://github.com/a2ui-project/a2ui/blob/main/specification/v1_0/extensions/a2a/docs/a2ui_extension_specification.md, https://a2ui.org/specification/v1.0-evolution-guide/]
links: [genui-user-actions, genui-error-reporting, genui-a2ui-messages, genui-a2ui-v1-rc, genui-a2ui-v09-to-v10, genui-a2a-connector, genui-catalog-ids]
---
# Le flux UI va de l'agent vers le renderer ; le retour passe par `action`, `error` et les métadonnées du transport

Schémas relus le 2026-12-04 : v0.9 `client_to_server.json`, v1.0 `renderer_to_agent.json`. Chaque message porte `version` et exactement une autre clé.

**`action`** : envoyé quand l'utilisateur déclenche un composant qui a `action.event`.
- `name`, `surfaceId`, `sourceComponentId`, `timestamp` (ISO 8601) et `context` (objet résolu depuis le data model) sont requis (v0.9 et v1.0).
- v1.0 ajoute `userMessage` (résolu depuis `Action.event.userMessage`) et `metadata.extensions`, facultatifs.

**`error`** : erreur côté renderer. Validation : `{code: "VALIDATION_FAILED", surfaceId, path, message}` ; v1.0 ajoute les codes `UNALLOWED_PARENT` et `UNALLOWED_CHILD`. Erreur générique : `{code, message, surfaceId}` en v0.9 ; en v1.0, `surfaceId` **ou** `functionCallId` (exclusifs).

**v1.0 seulement** : `callAgentFunction {surfaceId, functionCallId, callFunction}` (le renderer appelle une fonction de l'agent, réponse `agentFunctionResponse`) et `rendererFunctionResponse` (réponse à un `callRendererFunction` de l'agent).

**Métadonnées** (pas des messages A2UI de premier rang) :

| | v0.9 | v1.0 |
|---|---|---|
| Capacités | `a2uiClientCapabilities` = `{"v0.9": {supportedCatalogIds[], inlineCatalogs[]?}}` | `a2uiRendererCapabilities` = `{"1.0": {...}}` |
| Data model | `a2uiClientDataModel` = `{version: "v0.9", surfaces: {id: dataModel}}` | `a2uiRendererDataModel`, `version: "1.0"` |

- Les capacités sont **indexées par version** ; `supportedCatalogIds` est requis. Le data model part avec chaque message si `createSurface.sendDataModel` vaut true.
- Côté agent : capacités `server_capabilities.json` (v0.9) / `agent_capabilities.json` (v1.0) — catalogues générables, `acceptsInlineCatalogs` — via l'AgentCard A2A ou l'initialisation MCP.

**Actions locales :** `action.functionCall` (ex. `openUrl`) s'exécute sur le renderer et ne produit pas de message.

⚠️ Pièges
- `context` ne contient que ce que l'agent a déclaré. Pour récupérer tout le formulaire, mettre `sendDataModel: true` ou lister les liaisons dans le contexte (`path` en v0.9, `@path` en v1.0).
- v1.0 (extension A2A) : un message sans entrée `a2uiRendererCapabilities` pour sa version vaut « pas d'A2UI » pour ce tour ; l'agent ne doit pas répondre en `application/a2ui+json`.

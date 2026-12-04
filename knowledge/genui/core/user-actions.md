---
id: genui-user-actions
title: Actions utilisateur renvoyées à l'agent (a2ui_core)
tags: [genui, a2ui, a2ui_core, events, actions]
status: verified
updated: 2026-12-04
sources: [https://github.com/google/A2UI/blob/main/specification/v0_9_1/docs/a2ui_protocol.md, https://pub.dev/packages/a2ui_core/versions/0.10.0, https://pub.dev/packages/a2ui_flutter/versions/0.6.0, https://github.com/a2ui-project/a2ui/blob/main/.agents/skills/a2ui-migration/references/dart_genui_to_1_0.md]
links: [genui-data-model, genui-a2ui-client-messages, genui-architecture, genui-voice-bridge, genui-custom-catalog-item]
---
# Un clic devient un `A2uiRendererAction` ; l'app l'envoie (ou non) en message `action`

Le composant porte un `action` défini par l'agent :

```json
{"id": "ok", "component": "Button", "child": "ok_label",
 "action": {"event": {"name": "confirm_rdv", "context": {"date": {"path": "/rdv/date"}}}}}
```

Pipeline (`a2ui_core` 0.10.0, `a2ui_flutter` 0.6.0) :
1. Le `builder` du composant appelle `unawaited(props.action('action')?.call())` depuis le geste ; le contexte est résolu par le moteur.
2. L'action sort sur `processor.model.onAction` (aussi `surface.onAction`, ou le paramètre `onAction:` du processeur) en `A2uiRendererAction` (`name`, `surfaceId`, `sourceComponentId`, `timestamp`, `context`).
3. L'écouteur choisit : traitement local, ou envoi de `ActionMessage(version: 'v0.9', action: action).toJson()`, soit `{"version":"v0.9","action":{...}}`, avec le cadrage attendu par le backend.

```dart
processor.model.onAction.subscribe((action) {
  if (action.name == 'openDetails') return showDetails(action.context); // local
  send(ActionMessage(version: A2uiProtocolVersion.v0_9.jsonValue, action: action).toJson());
});
```

- **Pas d'`ActionDelegate`** : la décision locale/agent se prend dans l'écouteur, par `action.name` (et `action.surfaceId` pour une politique par surface). Aucun `BuildContext` n'est fourni.
- **Action locale :** `{"functionCall": {"call": "openUrl", ...}}` s'exécute côté client ; `openUrl` échoue si l'app n'a pas passé `openUrl:` à `basicCatalog()` (seuls `http`, `https`, `mailto`, `tel`).
- Action hors schéma : `node.context!.dispatchAction({'event': {'name': ..., 'context': {...}}})`.

⚠️ Pièges
- Rien n'est envoyé si l'app ne s'abonne pas à `onAction` : les clics sont perdus en silence.
- `ActionMessage.toJson()` ajoute un `timestamp` UTC et, s'ils sont posés, `userMessage`, `catalogId`, `metadata` (clés v1.0) : un backend v0.9 strict qui les refuse ne reçoit que `name`, `surfaceId`, `sourceComponentId`, `timestamp`, `context` (guide de migration).
- Avec des surfaces v0.9 et v1.0 actives, prendre `getSurface(action.surfaceId)?.protocolVersion` comme version du message.
- Une action `functionCall`, ou sans `name`, passée à `surface.dispatchAction` est signalée `INVALID_ACTION` sur `onError`.

## `genui` 0.10.4 (historique jusqu'à la migration du code)
- `itemContext.dispatchEvent(UserActionEvent(...))` → `ActionDelegate` de `Surface` → `SurfaceController.handleUiEvent` → `onSubmit` en `ChatMessage` avec `UiInteractionPart`, renvoyé au LLM par `Conversation`.
- Le JSON interne `{"version":"v0.9","action":{...}}` est inchangé : un backend qui le lit continue de fonctionner si l'app garde le cadrage externe.
